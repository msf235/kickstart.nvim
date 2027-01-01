-- Inverse search for markdown-preview.nvim: double-click in the browser preview
-- to move the cursor to that place in Neovim.
--
-- The browser side is extras/markdown-preview-jump.user.js (install it with
-- Violentmonkey). It sends a POST request to a small listener that runs here.
-- Each Neovim session picks a free preview port P and listens on
-- P + PORT_OFFSET, so a click always reaches the session that owns the page.
local M = {}

-- Keep these in sync with the userscript.
local FIRST_PORT, LAST_PORT = 18100, 18999
local PORT_OFFSET = 1000

local MAX_REQUEST = 64 * 1024

local function listen(port, on_connection)
  local server = assert(vim.uv.new_tcp())
  -- libuv may report a port that is in use from either bind or listen
  if server:bind('127.0.0.1', port) and server:listen(16, on_connection) then
    return server
  end
  server:close()
end

--- Blank out math and link targets, keeping byte offsets, so that searches for
--- plain words only match text that is visible as such in the preview.
local function mask(text)
  local function blank(s)
    return (s:gsub('[^\n]', '\1'))
  end
  text = text:gsub('%$%$.-%$%$', blank)
  text = text:gsub('%$[^$]+%$', blank)
  return (text:gsub('%]%b()', blank))
end

--- Byte offset of the nth occurrence of needle, treating any whitespace alike.
--- Falls back to the last occurrence if there are fewer than n.
local function find_nth(text, needle, n)
  local parts = vim.split(vim.trim(needle), '%s+')
  local pattern = table.concat(vim.tbl_map(vim.pesc, parts), '%s+')
  if pattern == '' then
    return
  end
  local found, init = nil, 1
  for _ = 1, n do
    local s, e = text:find(pattern, init)
    if not s then
      break
    end
    found, init = s, e + 1
  end
  return found
end

--- Find the position (1-based line, 0-based column) that a click refers to.
---@param lines string[] all lines of the buffer
---@param msg table see the userscript for the fields
function M.locate(lines, msg)
  local first = math.max(1, math.min(msg.line, #lines))
  local last = math.max(first, math.min(msg.last or #lines, #lines))
  local text = table.concat(vim.list_slice(lines, first, last), '\n')

  local offset
  if type(msg.needle) == 'string' and #msg.needle <= 4000 then
    local haystack = msg.kind == 'word' and mask(text) or text
    local ok, result = pcall(find_nth, haystack, msg.needle, math.max(1, msg.nth or 1))
    offset = ok and result or nil
  end
  if not offset then
    return first, 0
  end
  local before = text:sub(1, offset - 1)
  local _, newlines = before:gsub('\n', '')
  return first + newlines, #before:match '[^\n]*$'
end

local function jump(msg)
  local buf = msg.bufnr
  if not vim.api.nvim_buf_is_loaded(buf) then
    return
  end
  if not vim.tbl_contains(vim.g.mkdp_filetypes or { 'markdown' }, vim.bo[buf].filetype) then
    return
  end

  local marked = false
  if vim.api.nvim_get_current_buf() ~= buf then
    local win = vim.fn.bufwinid(buf) -- a window in this tab page
    if win == -1 then
      win = vim.fn.win_findbuf(buf)[1] or -1
    end
    if win ~= -1 then
      vim.api.nvim_set_current_win(win)
    elseif vim.bo.buftype ~= '' or vim.api.nvim_win_get_config(0).relative ~= '' or vim.wo.winfixbuf then
      vim.cmd('sbuffer ' .. buf) -- leave terminals, pickers etc. alone
    else
      vim.cmd "normal! m'" -- so that <C-o> goes back
      marked = true
      vim.api.nvim_win_set_buf(0, buf)
    end
  end

  local line, col = M.locate(vim.api.nvim_buf_get_lines(buf, 0, -1, false), msg)
  if not marked then
    vim.cmd "normal! m'"
  end
  vim.api.nvim_win_set_cursor(0, { line, col })
  vim.cmd 'normal! zvzz'
  vim.cmd 'redraw'
end

local function is_int(x)
  return type(x) == 'number' and x == math.floor(x) and x >= 1 and x < 2 ^ 31
end

--- Validate a complete request. Returns the HTTP status and the message.
local function parse(head, body, preview_port)
  if not head:find '^POST /jump HTTP/1%.[01]\r\n' then
    return '404 Not Found'
  end
  -- Browsers always send Origin here, and pages cannot forge it, so this keeps
  -- other websites from moving the cursor.
  local origin = head:match '\r\n[Oo]rigin: *([^\r]+)'
  if origin ~= 'http://localhost:' .. preview_port and origin ~= 'http://127.0.0.1:' .. preview_port then
    return '403 Forbidden'
  end
  local ok, msg = pcall(vim.json.decode, body, { luanil = { object = true } })
  if
    not ok
    or type(msg) ~= 'table'
    or not (is_int(msg.bufnr) and is_int(msg.line))
    or not (msg.last == nil or is_int(msg.last))
    or not (msg.nth == nil or is_int(msg.nth))
  then
    return '400 Bad Request'
  end
  return '204 No Content', msg, origin
end

local function handle(client, preview_port)
  local data = ''
  local function close()
    if not client:is_closing() then
      client:close()
    end
  end
  client:read_start(function(err, chunk)
    if err or not chunk then
      return close()
    end
    data = data .. chunk
    if #data > MAX_REQUEST then
      return close()
    end
    local _, head_end = data:find('\r\n\r\n', 1, true)
    if not head_end then
      return
    end
    local head = data:sub(1, head_end)
    local length = tonumber(head:lower():match '\r\ncontent%-length: *(%d+)') or 0
    if #data < head_end + length then
      return
    end
    client:read_stop()
    local status, msg, origin = parse(head, data:sub(head_end + 1, head_end + length), preview_port)
    local reply = { 'HTTP/1.1 ' .. status, 'Connection: close' }
    if origin then
      reply[#reply + 1] = 'Access-Control-Allow-Origin: ' .. origin
    end
    client:write(table.concat(reply, '\r\n') .. '\r\n\r\n', close)
    if msg then
      vim.schedule(function()
        local ok, e = pcall(jump, msg)
        if not ok then
          vim.notify('preview_jump: ' .. e, vim.log.levels.WARN)
        end
      end)
    end
  end)
end

local server

--- Start the listener and point markdown-preview.nvim at the matching port.
function M.start()
  if server then
    return
  end
  for port = FIRST_PORT, LAST_PORT do
    local candidate
    candidate = listen(port + PORT_OFFSET, function(err)
      if err then
        return
      end
      local client = assert(vim.uv.new_tcp())
      candidate:accept(client)
      handle(client, port)
    end)
    if candidate then
      local probe = listen(port, function() end)
      if probe then
        probe:close()
        server = candidate
        vim.g.mkdp_port = port
        return
      end
      candidate:close()
    end
  end
  vim.notify('preview_jump: no free port, double-click jumps are off', vim.log.levels.WARN)
end

--- Start on the first markdown buffer, so other sessions open no port.
function M.setup()
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('preview_jump', { clear = true }),
    pattern = 'markdown',
    once = true,
    callback = M.start,
  })
end

return M
