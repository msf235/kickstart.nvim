return {
  { -- Autocompletion
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      -- Snippet Engine
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        -- config = function() # TODO: fix, maybe by changing path
        --   require('luasnip.loaders.from_vscode').lazy_load { paths = { '.snippets' } }
        -- end,
        build = (function()
          -- Build Step is needed for regex support in snippets.
          -- This step is not supported in many windows environments.
          -- Remove the below condition to re-enable on windows.
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          -- `friendly-snippets` contains a variety of premade snippets.
          --    See the README about individual language/framework/plugin snippets:
          --    https://github.com/rafamadriz/friendly-snippets
          -- {
          --   'rafamadriz/friendly-snippets',
          --   config = function()
          --     require('luasnip.loaders.from_vscode').lazy_load()
          --   end,
          -- },
        },
        -- opts = {},
      },
      'folke/lazydev.nvim',
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        -- 'default' (recommended) for mappings similar to built-in completions
        --   <c-y> to accept ([y]es) the completion.
        --    This will auto-import if your LSP supports it.
        --    This will expand snippets if the LSP sent a snippet.
        -- 'super-tab' for tab to accept
        -- 'enter' for enter to accept
        -- 'none' for no mappings
        --
        -- For an understanding of why the 'default' preset is recommended,
        -- you will need to read `:help ins-completion`
        --
        -- No, but seriously. Please read `:help ins-completion`, it is really good!
        --
        -- All presets have the following mappings:
        -- <tab>/<s-tab>: move to right/left of your snippet expansion
        -- <c-space>: Open menu or open docs if already open
        -- <c-n>/<c-p> or <up>/<down>: Select next/previous item
        -- <c-e>: Hide menu
        -- <c-k>: Toggle signature help
        --
        -- See :h blink-cmp-config-keymap for defining your own keymap
        preset = 'default',
        ['<Tab>'] = {
          -- first, try a LuaSnip expand or jump, but schedule it so it
          -- doesn’t violate Blink’s “no buffer edits” rule
          function(cmp)
            local ls = require 'luasnip'
            if ls.expand_or_jumpable() then
              vim.schedule(function()
                ls.expand_or_jump()
              end)
              return true
            end
          end,
          -- next, if we’re already inside a snippet, jump to the next placeholder
          'snippet_forward',
          -- finally, fall back to Blink’s normal <Tab> (completion movement, indent, etc.)
          'fallback',
        },

        -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
        --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
      },

      appearance = {
        -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = 'mono',
        -- Blink does not expose its default kind icons so you must copy them all (or set your custom ones)
        kind_icons = {
          Text = '󰉿',
          Method = '󰊕',
          Function = '󰊕',
          Constructor = '󰒓',

          Field = '󰜢',
          Variable = '󰆦',
          Property = '󰖷',

          Class = '󱡠',
          Interface = '󱡠',
          Struct = '󱡠',
          Module = '󰅩',

          Unit = '󰪚',
          Value = '󰦨',
          Enum = '󰦨',
          EnumMember = '󰦨',

          Keyword = '󰻾',
          Constant = '󰏿',

          Snippet = '󱄽',
          Color = '󰏘',
          File = '󰈔',
          Reference = '󰬲',
          Folder = '󰉋',
          Event = '󱐋',
          Operator = '󰪚',
          TypeParameter = '󰬛',
        },
      },

      completion = {
        -- By default, you may press `<c-space>` to show the documentation.
        -- Optionally, set `auto_show = true` to show the documentation after a delay.
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = {
          lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
        },
      },

      snippets = { preset = 'luasnip' },

      -- The 'cmdline' preset does not map the arrow keys. With the menu closed
      -- they fall back to browsing command history.
      cmdline = {
        keymap = {
          preset = 'cmdline',
          ['<Up>'] = { 'select_prev', 'fallback' },
          ['<Down>'] = { 'select_next', 'fallback' },
        },
      },

      -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
      -- which automatically downloads a prebuilt binary when enabled.
      --
      -- By default, we use the Lua implementation instead, but you may enable
      -- the rust implementation via `'prefer_rust_with_warning'`
      --
      -- See :h blink-cmp-config-fuzzy for more information
      fuzzy = { implementation = 'lua' },

      -- Shows a signature help window while you type arguments for a function
      signature = { enabled = true },
    },
  },

  { -- Autoformat
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    init = function()
      _G.wparwrap = function(width)
        width = tonumber(width)
        if not width then
          vim.notify('wparwrap requires a numeric width', vim.log.levels.ERROR)
          return
        end

        require('conform').formatters.par_textwrap.args = { 'w' .. width }
      end

      vim.api.nvim_create_user_command('Wparwrap', function(args)
        _G.wparwrap(args.args)
      end, {
        nargs = 1,
        desc = 'Set par text wrap width for this Neovim session',
      })
    end,
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,

      -- Keep your function-based format_on_save, but make TeX NOT fall back to LSP.
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
          return nil
        end

        local ft = vim.bo[bufnr].filetype
        -- local disable_filetypes = { c = true, cpp = true }
        local disable_filetypes = {}
        if disable_filetypes[ft] then
          return nil
        end
        -- For TeX, we want only the external tool (latexindent), no LSP fallback.
        if ft == 'tex' or ft == 'plaintex' then
          return { timeout_ms = 5000, lsp_format = false }
        end
        -- Everything else can still fall back to LSP if no external formatter exists.
        return { timeout_ms = 5000, lsp_format = 'fallback' }
      end,

      formatters_by_ft = {
        lua = { 'stylua' },
        -- python = { 'isort', 'black' },
        python = { 'isort', 'ruff' },
        tex = { 'latexindent' },
        plaintex = { 'latexindent' },
        text = { 'par_textwrap' },
        markdown = { 'mdformat' },
        json = { 'prettier' },
        jsonc = { 'prettier' },
        cpp = { 'clang_format' },
        c = { 'clang_format' },
        -- text = { 'par_textwrap' },
        -- markdown = { 'par_textwrap' },
      },

      -- Configure latexindent with flags that enforce hard-wrap
      formatters = {
        latexindent = {
          -- Read TeX from STDIN and write formatted TeX to STDOUT
          -- -m = modify line breaks (hard-wrap)
          -- -y = override default settings inline
          -- -l <file> = use project-local yaml
          args = { '-m', "-y=defaultIndent:'  '", '-l', '.latexindent.yaml', '-' },
          stdin = true,
        },
        par_textwrap = {
          command = 'par',
          args = { 'w80' }, -- wrap to 80 cols; change if you prefer
          stdin = true,
        },
        prettier = {
          prepend_args = { '--print-width', '80' },
        },
      },
    },
  },

  -- {
  --   'kkrampis/codex.nvim',
  --   lazy = true,
  --   cmd = { 'Codex', 'CodexToggle' }, -- Optional: Load only on command execution
  --   keys = {
  --     {
  --       '<leader>ac', -- Change this to your preferred keybinding
  --       function()
  --         require('codex').toggle()
  --       end,
  --       desc = 'Toggle Codex popup or side-panel',
  --       mode = { 'n', 't' },
  --     },
  --   },
  --   opts = {
  --     keymaps = {
  --       toggle = nil, -- Keybind to toggle Codex window (Disabled by default, watch out for conflicts)
  --       quit = '<C-q>', -- Keybind to close the Codex window (default: Ctrl + q)
  --     }, -- Disable internal default keymap (<leader>cc -> :CodexToggle)
  --     border = 'rounded', -- Options: 'single', 'double', or 'rounded'
  --     width = 0.8, -- Width of the floating window (0.0 to 1.0)
  --     height = 0.8, -- Height of the floating window (0.0 to 1.0)
  --     model = nil, -- Optional: pass a string to use a specific model (e.g., 'o3-mini')
  --     autoinstall = true, -- Automatically install the Codex CLI if not found
  --     panel = true, -- Open Codex in a side-panel (vertical split) instead of floating window
  --     use_buffer = false, -- Capture Codex stdout into a normal buffer instead of a terminal buffer
  --   },
  -- },

  { -- AI CLIs (Claude Code, opencode, ...) in a side terminal
    'folke/sidekick.nvim',
    dependencies = {
      -- Used for the prompt and CLI pickers
      { 'folke/snacks.nvim', opts = { input = {}, picker = {}, terminal = {} } },
    },
    init = function()
      -- Pick up files edited by the AI CLIs
      vim.o.autoread = true
    end,
    opts = {
      nes = { enabled = false }, -- Copilot "next edit suggestions"
      cli = {
        mux = { enabled = true, backend = 'tmux' }, -- keep sessions alive in tmux
      },
    },
    keys = {
      { '<leader>a', '', desc = '+ai', mode = { 'n', 'x' } },
      {
        '<leader>aa',
        function()
          require('sidekick.cli').toggle()
        end,
        desc = 'Toggle AI CLI',
      },
      {
        '<leader>ac',
        function()
          require('sidekick.cli').toggle { name = 'claude', focus = true }
        end,
        desc = 'Toggle Claude',
      },
      {
        '<leader>ao',
        function()
          require('sidekick.cli').toggle { name = 'opencode', focus = true }
        end,
        desc = 'Toggle opencode',
      },
      {
        '<leader>as',
        function()
          require('sidekick.cli').select { filter = { installed = true } }
        end,
        desc = 'Select AI CLI',
      },
      {
        '<leader>ad',
        function()
          require('sidekick.cli').close()
        end,
        desc = 'Detach AI CLI session',
      },
      {
        '<leader>at',
        function()
          require('sidekick.cli').send { msg = '{this}' }
        end,
        desc = 'Send this (location / selection)',
        mode = { 'n', 'x' },
      },
      {
        '<leader>av',
        function()
          require('sidekick.cli').send { msg = '{selection}' }
        end,
        desc = 'Send selection',
        mode = 'x',
      },
      {
        '<leader>af',
        function()
          require('sidekick.cli').send { msg = '{file}' }
        end,
        desc = 'Send file',
      },
      {
        '<leader>ap',
        function()
          require('sidekick.cli').prompt()
        end,
        desc = 'Pick AI prompt',
        mode = { 'n', 'x' },
      },
    },
  },

  {
    'iamcco/markdown-preview.nvim',
    ft = { 'markdown' },
    cmd = {
      'MarkdownPreview',
      'MarkdownPreviewStop',
      'MarkdownPreviewToggle',
    },
    -- Run as a shell build so lazy.nvim waits for it and reports failures
    build = 'cd app && ./install.sh',
    init = function()
      vim.g.mkdp_browser = 'firefox'
      vim.g.mkdp_auto_close = 0 -- keep previews open when switching buffers
      -- Double-click in the preview to jump here, see extras/markdown-preview-jump.user.js
      require('custom.preview_jump').setup()
    end,
  },
  {
    'lervag/vimtex',
    lazy = false, -- we don't want to lazy load VimTeX
    -- tag = "v2.15", -- uncomment to pin to a specific release
    init = function()
      -- VimTeX configuration goes here, e.g.
      vim.g.vimtex_view_method = 'zathura_simple'
      -- vim.g.vimtex_view_method = 'skim'
      vim.g.vimtex_compiler_latexmk = { out_dir = 'build' }
      vim.g.vimtex_indent_lists = {}
    end,
  },
}
