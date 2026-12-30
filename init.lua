--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp documentation,
    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = false

-- [[ Setting options ]]
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.o.number = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
-- vim.o.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.o.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.o.showmode = false

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
-- vim.schedule(function()
--   vim.o.clipboard = 'unnamedplus'
-- end)

-- Enable break indent
vim.o.breakindent = true

-- Disable continue comments on newline
vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function()
    vim.opt_local.formatoptions:remove { 'r', 'o' }
  end,
})

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.o.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250

-- Decrease mapped sequence wait time
vim.o.timeoutlen = 300

-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
--
--  Notice listchars is set using `vim.opt` instead of `vim.o`.
--  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
--   See `:help lua-options`
--   and `:help lua-options-guide`
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.o.inccommand = 'split'

-- Show which line your cursor is on
vim.o.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.o.scrolloff = 10

-- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s)
-- See `:help 'confirm'`
vim.o.confirm = true

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode.
-- If a floating window is open (like LSP hover), close it first.
vim.keymap.set('n', '<Esc>', function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local config = vim.api.nvim_win_get_config(win)
    if config.relative ~= '' then
      vim.api.nvim_win_close(win, false)
      return
    end
  end

  vim.cmd.nohlsearch()
end)

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- TIP: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Reopen files at the last cursor position
--  See `:help restore-cursor`
vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Restore last cursor position when opening a file',
  group = vim.api.nvim_create_augroup('restore-cursor', { clear = true }),
  callback = function(args)
    -- Wait until the filetype is known, so commit messages and diffs can be skipped
    vim.api.nvim_create_autocmd('BufWinEnter', {
      buffer = args.buf,
      once = true,
      callback = function()
        local ft = vim.bo[args.buf].filetype
        if ft:match 'commit' or ft:match 'rebase' or vim.wo.diff then
          return
        end
        local line = vim.api.nvim_buf_get_mark(args.buf, '"')[1]
        -- Only jump if the cursor is still on line 1, so `nvim +42 file` is respected
        if line > 1 and line <= vim.api.nvim_buf_line_count(args.buf) and vim.fn.line '.' == 1 then
          vim.cmd 'normal! g`"zv'
        end
      end,
    })
  end,
})

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ Extra custom keymap configurations ]]
require 'custom.config.keymaps'

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  -- NOTE: Plugins can be added with a link (or for a github repo: 'owner/repo' link).
  { -- Detect tabstop and shiftwidth automatically
    'NMAC427/guess-indent.nvim',
    config = function()
      require('guess-indent').setup {
        filetype_exclude = {
          'netrw',
          'tutor',
          'lua',
        },
      }
    end,
  },
  {
    'arnamak/stay-centered.nvim',
    lazy = false,
    opts = {},
  },
  { 'eraserhd/parinfer-rust', build = 'cargo build --release' },
  { 'HiPhish/rainbow-delimiters.nvim' },

  -- NOTE: Plugins can also be added by using a table,
  -- with the first argument being the link and the following
  -- keys can be used to configure plugin behavior/loading/etc.
  --
  -- Use `opts = {}` to automatically pass options to a plugin's `setup()` function, forcing the plugin to be loaded.
  --

  -- Alternatively, use `config = function() ... end` for full control over the configuration.
  -- If you prefer to call `setup` explicitly, use:
  --    {
  --        'lewis6991/gitsigns.nvim',
  --        config = function()
  --            require('gitsigns').setup({
  --                -- Your gitsigns configuration here
  --            })
  --        end,
  --    }
  --
  -- Here is a more advanced example where we pass configuration
  -- options to `gitsigns.nvim`.
  --
  -- See `:help gitsigns` to understand what the configuration keys do

  -- NOTE: Plugins can also be configured to run Lua code when they are loaded.
  --
  -- This is often very useful to both group configuration, as well as handle
  -- lazy loading plugins that don't need to be loaded immediately at startup.
  --
  -- For example, in the following configuration, we use:
  --  event = 'VimEnter'
  --
  -- which loads which-key before all the UI elements are loaded. Events can be
  -- normal autocommands events (`:help autocmd-events`).
  --
  -- Then, because we use the `opts` key (recommended), the configuration runs
  -- after the plugin has been loaded as `require(MODULE).setup(opts)`.

  -- NOTE: Plugins can specify dependencies.
  --
  -- The dependencies are proper plugin specifications as well - anything
  -- you do for a plugin at the top level, you can do for a dependency.
  --
  -- Use the `dependencies` key to specify the dependencies of a particular plugin

  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug',
  -- require 'kickstart.plugins.indent_line',
  -- require 'kickstart.plugins.lint',
  -- require 'kickstart.plugins.autopairs',
  -- require 'kickstart.plugins.neo-tree',
  -- require 'kickstart.plugins.gitsigns', -- adds gitsigns recommend keymaps

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    This is the easiest way to modularize your config.
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  { import = 'custom.plugins' },
  {
    'folke/persistence.nvim',
    event = 'BufReadPre', -- this will only start session saving when an actual file was opened
    opts = {
      -- add any custom options here
    },
  },
  { -- Collection of various small independent plugins/modules
    'echasnovski/mini.nvim',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]paren
      --  - yinq - [Y]ank [I]nside [N]ext [Q]uote
      --  - ci'  - [C]hange [I]nside [']quote
      require('mini.ai').setup { n_lines = 500 }
      require('mini.sessions').setup {
        -- Whether to read default session if Neovim opened without file arguments
        autoread = false,

        -- Whether to write currently read session before leaving it
        autowrite = true,

        -- Global sessions ('' disables)
        directory = '',

        -- File for local session (use `''` to disable)
        file = '.session.vim',
      }

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - sd'   - [S]urround [D]elete [']quotes
      -- - sr)'  - [S]urround [R]eplace [)] [']
      require('mini.surround').setup()

      require('mini.files').setup()

      -- Simple and easy statusline.
      --  You could remove this setup call if you don't like it,
      --  and try some other statusline plugin
      local statusline = require 'mini.statusline'
      -- set use_icons to true if you have a Nerd Font
      statusline.setup {
        use_icons = vim.g.have_nerd_font,
        content = {
          active = function()
            local mode, mode_hl = MiniStatusline.section_mode { trunc_width = 120 }
            local git = MiniStatusline.section_git { trunc_width = 40 }
            local diff = MiniStatusline.section_diff { trunc_width = 75 }
            local diagnostics = MiniStatusline.section_diagnostics { trunc_width = 75 }
            local lsp = MiniStatusline.section_lsp { trunc_width = 75 }
            local filename = MiniStatusline.section_filename { trunc_width = 140 }
            local fileinfo = MiniStatusline.section_fileinfo { trunc_width = 120 }
            local location = MiniStatusline.section_location { trunc_width = 75 }
            local search = MiniStatusline.section_searchcount { trunc_width = 75 }

            return MiniStatusline.combine_groups {
              { hl = mode_hl, strings = { mode } },
              { hl = 'MiniStatuslineDevinfo', strings = { git, diff, diagnostics, lsp } },
              '%<',
              { hl = 'MiniStatuslineFilename', strings = { filename } },
              '%=',
              { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
              { hl = mode_hl, strings = { search, location } },
            }
          end,
          inactive = function()
            -- Use same content as active
            return MiniStatusline.config.content.active()
          end,
        },
      }

      -- You can configure sections in the statusline by overriding their
      -- default behavior. For example, here we set the section for
      -- cursor location to LINE:COLUMN
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v'
      end

      -- ... and there is more!
      --  Check out: https://github.com/echasnovski/mini.nvim
    end,
  },
  --
  -- For additional information with loading, sourcing and examples see `:help lazy.nvim-🔌-plugin-spec`
  -- Or use telescope!
  -- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
  -- you can continue same window with `<space>sr` which resumes last telescope search
}, {
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- ========= Begin custom changes =======================
vim.opt.expandtab = true -- insert spaces on <Tab>
vim.opt.tabstop = 2 -- display existing tabs as two spaces
vim.opt.softtabstop = 2 -- <Tab>/<BS> insert/delete two spaces
vim.opt.shiftwidth = 2 -- indent operations use two spaces

-- require('luasnip.loaders.from_vscode').lazy_load { paths = { './snippets' } }

local function go_to_lineno(filepath)
  -- Define the log file path
  local log_file = vim.fn.expand(filepath)

  -- Check if the log file exists
  if vim.fn.filereadable(log_file) == 0 then
    print('Log file not found: ' .. log_file)
    return
  end

  -- Read all lines from the file
  local lines = vim.fn.readfile(log_file)
  if #lines == 0 then
    print 'No entries in the log file.'
    return
  end

  -- Get the last line
  local last_entry = lines[#lines]

  -- Split the line into filepath and line number
  local filepath, linenumber = last_entry:match '(.+):(%d+)'
  if filepath and linenumber then
    -- Open the file and go to the specified line
    vim.cmd('edit ' .. filepath)
    vim.cmd(linenumber)
  else
    print 'Invalid format in log file.'
  end
end

local function go_to_breakpoint()
  go_to_lineno '$HOME/.cache/pdb/latest_lineno'
end

local function go_to_error()
  go_to_lineno '$HOME/.cache/pdb/last_error_line'
end

vim.api.nvim_create_user_command('GoToBreakpoint', go_to_breakpoint, {})
vim.api.nvim_create_user_command('GoToError', go_to_error, {})

vim.keymap.set('n', 'gb', ':GoToBreakpoint<CR>', { silent = true, desc = 'Go To Breakpoint' })

-- Set descriptions for which-key
vim.keymap.set('n', '<leader>d', '', { desc = '+diff / git' })
vim.keymap.set('n', '<leader>s', '', { desc = 'search' })
-- vim.keymap.set('n', '<leader>u', '', { desc = 'ui' })

require('luasnip.loaders.from_vscode').lazy_load { paths = { './snippets' } }

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'netrw',
  callback = function()
    vim.keymap.set('n', 'q', ':Rex<CR>', { buffer = true })
  end,
})

-- Terminal-mode split navigation (works in sidekick's AI terminals, and any :terminal)
local function tmap(lhs, wincmd, desc)
  vim.keymap.set('t', lhs, [[<C-\><C-n><C-w>]] .. wincmd, {
    noremap = true,
    silent = true,
    desc = desc,
  })
end

tmap('<C-h>', 'h', 'Move focus to the left window (terminal)')
tmap('<C-j>', 'j', 'Move focus to the lower window (terminal)')
tmap('<C-k>', 'k', 'Move focus to the upper window (terminal)')
tmap('<C-l>', 'l', 'Move focus to the right window (terminal)')

-- Auto-read local session on startup if no files are specified
local minisessions = require 'mini.sessions'
if vim.fn.argc() == 0 and vim.fn.empty(vim.v.this_session) == 1 then
  vim.schedule(function()
    local local_session = minisessions.detected['.session.vim']

    if local_session and local_session.type == 'local' then
      -- Local session exists, so read it
      minisessions.read '.session.vim'
    else
      -- No session file, so create and activate it
      minisessions.write '.session.vim'
    end
  end)
end

-- local capabilities = vim.lsp.protocol.make_client_capabilities()
-- local ok_cmp, cmp_lsp = pcall(require, 'cmp_nvim_lsp')
-- if ok_cmp then
--   capabilities = cmp_lsp.default_capabilities(capabilities)
-- end
--
-- -- -------------------------
-- -- clangd in podman container
-- -- -------------------------
--
-- local function podman_clangd_cmd(root)
--   return {
--     'podman',
--     'exec',
--     '-i',
--     '-w',
--     root,
--     CONTAINER,
--     'clangd',
--     '--compile-commands-dir=' .. (root .. '/build'),
--     '--background-index',
--     '--clang-tidy',
--     '--completion-style=detailed',
--     '--header-insertion=iwyu',
--     '--log=error',
--   }
-- end
--
-- servers.clangd = {
--   -- Set cmd at setup time; lspconfig will re-evaluate root_dir per project anyway.
--   cmd = podman_clangd_cmd(vim.loop.cwd()),
--   root_dir = require('lspconfig.util').root_pattern('.git', 'compile_commands.json', 'CMakeLists.txt'),
--   single_file_support = true,
--   on_new_config = function(new_config, new_root)
--     new_config.cmd = podman_clangd_cmd(new_root)
--   end,
-- }

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- clangd: use container if $CLANGD_IMAGE is set, otherwise use host clangd
-- Assumes Neovim 0.11+.

local ROOT_MARKERS = {
  '.clangd',
  '.clang-tidy',
  '.clang-format',
  'compile_commands.json',
  'compile_flags.txt',
  'configure.ac',
  '.git',
}

local function root_dir(bufnr)
  return vim.fs.root(bufnr, ROOT_MARKERS) or vim.uv.cwd()
end

local function container_cmd(root)
  local image = vim.env.CLANGD_IMAGE
  local runtime = vim.env.CLANGD_RUNTIME or 'podman'

  return {
    runtime,
    'run',
    '--interactive',
    '--network=none',
    '--workdir=' .. root,
    '--volume=' .. root .. ':' .. root .. ':z',
    '--tmpfs=/tmp',
    image,
    'clangd',
    '--background-index',
    '--clang-tidy',
  }
end

local function host_cmd()
  return { 'clangd', '--background-index', '--clang-tidy' }
end

vim.lsp.config('clangd', {
  name = 'clangd',
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
  root_markers = ROOT_MARKERS,

  -- fallback cmd; updated per-root via on_new_config
  cmd = (vim.env.CLANGD_IMAGE and container_cmd(vim.uv.cwd())) or host_cmd(),

  on_new_config = function(new_config, new_root_dir)
    if vim.env.CLANGD_IMAGE and vim.env.CLANGD_IMAGE ~= '' then
      new_config.cmd = container_cmd(new_root_dir)
    else
      new_config.cmd = host_cmd()
    end
  end,

  before_init = function(params)
    -- Helps with containerized servers, harmless on host
    params.processId = vim.NIL
  end,
})

vim.lsp.enable 'clangd'

-- Quick manual commands for debugging:
--   :LspInfo
--   :lua vim.print(vim.lsp.get_clients({bufnr=0}))
--   :e ~/.local/state/nvim/lsp.log

vim.api.nvim_set_hl(0, 'MatchParen', {
  -- fg = '#ffffff',
  -- bg = '#5f5f87',
  bold = true,
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
