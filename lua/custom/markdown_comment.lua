-- Comment toggling for markdown.
-- Neovim's built-in `gc` wraps every line in its own `<!-- -->`, and mdformat then separates
-- those lines with blank lines. Here a multi-line range becomes a single comment instead:
--   <!--
--   text
--   -->
local M = {}

local function get_line(l)
  return vim.api.nvim_buf_get_lines(0, l - 1, l, false)[1]
end

local function set_lines(from, to, lines)
  vim.api.nvim_buf_set_lines(0, from - 1, to, false, lines)
end

local function is_blank(line)
  return line:find '^%s*$' ~= nil
end

--- Fenced code or front matter containing the line, if any.
local function code_node(l)
  local col = #get_line(l):match '^%s*'
  local node = vim.treesitter.get_node { pos = { l - 1, col }, lang = 'markdown', ignore_injections = true }
  while node do
    local type = node:type()
    if type == 'code_fence_content' or type == 'minus_metadata' or type == 'plus_metadata' then
      return node
    end
    node = node:parent()
  end
end

local function in_code(from, to)
  local parser = vim.treesitter.get_parser(0, 'markdown', { error = false })
  if not parser then
    return false
  end
  parser:parse()
  local first, last = code_node(from), code_node(to)
  return first ~= nil and last ~= nil and first:equal(last)
end

--- First and last line of the multi-line comment that contains the whole range, if any.
local function enclosing_comment(from, to)
  local first = from
  while not get_line(first):find '^%s*<!%-%-' do
    first = first - 1
    if first < 1 or get_line(first):find('-->', 1, true) then
      return
    end
  end
  for last = first, vim.api.nvim_buf_line_count(0) do
    local line = get_line(last)
    if line:find('-->', 1, true) then
      if last > first and last >= to and line:find '%-%->%s*$' then
        return first, last
      end
      return
    end
  end
end

local function uncomment_block(first, last)
  -- Last line first, so that `first` stays valid. Lines with only a delimiter are removed.
  local tail = get_line(last):gsub('%s*%-%->%s*$', '')
  set_lines(last, last, is_blank(tail) and {} or { tail })
  local head = get_line(first):gsub('^(%s*)<!%-%- ?', '%1')
  set_lines(first, first, is_blank(head) and {} or { head })
end

function M.toggle(from, to)
  while from < to and is_blank(get_line(from)) do
    from = from + 1
  end
  while to > from and is_blank(get_line(to)) do
    to = to - 1
  end
  if is_blank(get_line(from)) then
    return
  end

  local first, last = enclosing_comment(from, to)
  if first then
    return uncomment_block(first, last)
  end

  local lines = vim.api.nvim_buf_get_lines(0, from - 1, to, false)
  local indent, all_commented, has_end = nil, true, false
  for _, line in ipairs(lines) do
    if not is_blank(line) then
      local line_indent = line:match '^%s*'
      if not indent or #line_indent < #indent then
        indent = line_indent
      end
      all_commented = all_commented and line:find '^%s*<!%-%-.*%-%->%s*$' ~= nil
      has_end = has_end or line:find('-->', 1, true) ~= nil
    end
  end

  if all_commented then
    for i, line in ipairs(lines) do
      lines[i] = line:gsub('^(%s*)<!%-%- ?(.-) ?%-%->%s*$', '%1%2')
    end
    set_lines(from, to, lines)
  elseif has_end then
    vim.notify('Not commented: the text contains `-->`, which would end the comment early', vim.log.levels.WARN)
  elseif from == to then
    set_lines(from, to, { indent .. '<!-- ' .. lines[1]:sub(#indent + 1) .. ' -->' })
  else
    -- Insert around the text instead of replacing it, so that marks and cursor stay in place.
    set_lines(to + 1, to, { indent .. '-->' })
    set_lines(from, from - 1, { indent .. '<!--' })
  end
end

--- Called without arguments from an expression mapping, then as 'operatorfunc'.
function M.operator(mode)
  if mode == nil then
    vim.o.operatorfunc = "v:lua.require'custom.markdown_comment'.operator"
    return 'g@'
  end
  local from, to = vim.fn.line "'[", vim.fn.line "']"
  if from > to then
    return
  end
  if in_code(from, to) then
    -- Use the comment syntax of the code block's language.
    require('vim._comment').operator(mode)
  else
    M.toggle(from, to)
  end
end

function M.attach(buf)
  vim.keymap.set({ 'n', 'x' }, 'gc', M.operator, { buffer = buf, expr = true, desc = 'Toggle comment' })
  vim.keymap.set('n', 'gcc', function()
    return M.operator() .. '_'
  end, { buffer = buf, expr = true, desc = 'Toggle comment line' })
end

return M
