-----------------------------------------------------------------------
-- Dalton's Neovim
-----------------------------------------------------------------------

-------------------------------------------------
-- Core options
-------------------------------------------------
vim.o.encoding = "utf-8"
vim.o.mouse = "a"
vim.o.number = true
vim.o.relativenumber = false
vim.o.cursorline = true
vim.o.signcolumn = "yes"
vim.o.termguicolors = true
vim.o.background = "dark"
vim.o.updatetime = 300
vim.o.timeoutlen = 500
vim.o.clipboard = "unnamedplus"
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.smartindent = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.autoread = true

vim.g.mapleader = " "

-------------------------------------------------
-- Window resizing keymaps
-------------------------------------------------
vim.keymap.set("n", "<leader>rh", ":vertical resize -10<CR>", { silent = true })
vim.keymap.set("n", "<leader>rl", ":vertical resize +10<CR>", { silent = true })
vim.keymap.set("n", "<leader>rj", ":resize -5<CR>", { silent = true })
vim.keymap.set("n", "<leader>rk", ":resize +5<CR>", { silent = true })

-------------------------------------------------
-- Diagnostics
-------------------------------------------------
vim.diagnostic.config({
  virtual_text = {
    spacing = 4,
    prefix = "●",
    severity = { min = vim.diagnostic.severity.WARN },
  },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = "always",
    header = "",
    prefix = "",
  },
})

-------------------------------------------------
-- Auto-hover diagnostics
-------------------------------------------------
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, {
      focus = false,
      scope = "cursor",
      border = "rounded",
      source = "always",
    })
  end,
})

-------------------------------------------------
-- Auto reload changed files
-------------------------------------------------
vim.api.nvim_create_augroup("autoread", { clear = true })

vim.api.nvim_create_autocmd(
  { "BufEnter", "CursorHold", "FocusGained", "WinEnter" },
  {
    group = "autoread",
    command = "checktime",
  }
)

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = "autoread",
  callback = function()
    vim.notify("File changed on disk. Buffer reloaded.", vim.log.levels.INFO)
  end,
})

-------------------------------------------------
-- lazy.nvim bootstrap
-------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

-------------------------------------------------
-- Plugins
-------------------------------------------------
require("lazy").setup({

  -------------------------------------------------
  -- VS Code Dark Plus
  -------------------------------------------------
  {
    "Mofiqul/vscode.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("vscode").setup({
        style = "dark",
        transparent = false,
        italic_comments = true,

        color_overrides = {
          vscLineNumber = "#858585",
        },

        group_overrides = {
          Cursor = {
            fg = "#000000",
            bg = "#AEAFAD",
          },
        },
      })

      vim.cmd.colorscheme("vscode")
    end,
  },

  -------------------------------------------------
  -- Telescope
  -------------------------------------------------
  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
      },
    },
    config = function()
      local actions = require("telescope.actions")

      require("telescope").setup({
        defaults = {
          mappings = {
            i = {
              ["<CR>"] = actions.select_vertical,
            },
            n = {
              ["<CR>"] = actions.select_vertical,
            },
          },
        },
      })

      require("telescope").load_extension("fzf")

      local builtin = require("telescope.builtin")

      vim.keymap.set("n", "<leader>ff", function()
        builtin.find_files({ cwd = vim.fn.getcwd() })
      end, {})

      vim.keymap.set("n", "<leader>fg", function()
        builtin.live_grep({ cwd = vim.fn.getcwd() })
      end, {})

      vim.keymap.set("n", "<leader>fb", builtin.buffers, {})
      vim.keymap.set("n", "<leader>fh", builtin.help_tags, {})
      vim.keymap.set("n", "<leader>fo", builtin.oldfiles, {})
      vim.keymap.set("n", "<leader>fc", builtin.git_commits, {})
    end,
  },

  -------------------------------------------------
  -- NvimTree
  -------------------------------------------------
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local function on_attach(bufnr)
        local api = require("nvim-tree.api")

        local function opts(desc)
          return {
            desc = "nvim-tree: " .. desc,
            buffer = bufnr,
            noremap = true,
            silent = true,
            nowait = true,
          }
        end

        api.config.mappings.default_on_attach(bufnr)

        vim.keymap.set(
          "n",
          "<CR>",
          api.node.open.vertical,
          opts("Open: Vertical Split")
        )
      end

      require("nvim-tree").setup({
        view = {
          width = 30,
        },

        filters = {
          dotfiles = true,
          custom = {
            "OneDrive-*",
          },
        },

        filesystem_watchers = {
          enable = false,
        },

        on_attach = on_attach,
      })

      vim.keymap.set("n", "<C-n>", ":NvimTreeToggle<CR>", {
        silent = true,
      })
    end,
  },

  -------------------------------------------------
  -- Git blame + gutter signs
  -------------------------------------------------
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup({
        current_line_blame = true,
        current_line_blame_opts = {
          delay = 500,
        },
      })
    end,
  },

  -------------------------------------------------
  -- LazyGit integration
  -------------------------------------------------
  {
    "kdheepak/lazygit.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    config = function()
      vim.keymap.set("n", "<leader>gg", ":LazyGit<CR>", {
        silent = true,
      })
    end,
  },

  -------------------------------------------------
  -- Conflict resolution
  -------------------------------------------------
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    config = function()
      require("git-conflict").setup()
    end,
  },

  -------------------------------------------------
  -- Treesitter
  -------------------------------------------------
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      local status_ok, configs = pcall(
        require,
        "nvim-treesitter.configs"
      )

      if not status_ok then
        return
      end

      configs.setup({
        ensure_installed = {
          "python",
          "lua",
          "javascript",
          "typescript",
          "c",
          "cpp",
          "rust",
          "bash",
          "json",
          "yaml",
          "html",
          "css",
          "markdown",
          "groovy",
          "hcl",
          "terraform",
          "toml",
          "pdf",
        },

        highlight = {
          enable = true,
        },

        indent = {
          enable = true,
        },
      })
    end,
  },

  -------------------------------------------------
  -- Mason + LSP
  -------------------------------------------------
  {
    "neovim/nvim-lspconfig",
    lazy = false,

    dependencies = {
      {
        "williamboman/mason.nvim",
        lazy = false,
      },
      {
        "williamboman/mason-lspconfig.nvim",
        lazy = false,
      },
      "hrsh7th/cmp-nvim-lsp",
    },

    config = function()
      require("mason").setup()

      local mason_lspconfig = require("mason-lspconfig")

      mason_lspconfig.setup({
        ensure_installed = {
          "clangd",
          "lua_ls",
          "pyright",
          "ts_ls",
          "rust_analyzer",
          "jsonls",
          "yamlls",
          "bashls",
          "terraformls",
        },
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()

      capabilities = require("cmp_nvim_lsp").default_capabilities(
        capabilities
      )

      -- Default setup for all servers
      for _, server in ipairs({
        "pyright",
        "ts_ls",
        "rust_analyzer",
        "jsonls",
        "yamlls",
        "bashls",
        "terraformls",
      }) do
        vim.lsp.config(server, {
          capabilities = capabilities,
        })
      end

      -- Custom setups
      vim.lsp.config("clangd", {
        capabilities = capabilities,
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
        },
      })

      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = {
              globals = { "vim" },
            },
            workspace = {
              checkThirdParty = false,
            },
          },
        },
      })

      -- LSP keymaps
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local opts = {
            buffer = args.buf,
          }

          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
        end,
      })

      -- Semantic tokens
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(
            args.data.client_id
          )

          if client and client.server_capabilities.semanticTokensProvider then
            vim.lsp.semantic_tokens.start(args.buf, client.id)
          end
        end,
      })
    end,
  },

  -------------------------------------------------
  -- Completion
  -------------------------------------------------
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",

    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
    },

    config = function()
      local cmp = require("cmp")

      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ["<CR>"] = cmp.mapping.confirm({
            select = true,
          }),

          ["<C-n>"] = cmp.mapping.select_next_item(),
          ["<C-p>"] = cmp.mapping.select_prev_item(),
        }),

        sources = {
          { name = "nvim_lsp" },
          { name = "buffer" },
          { name = "path" },
        },
      })
    end,
  },

})
