-- Set leader key to Space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic editor preferences
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true  -- Highlight the current cursor line

-- Keep visual selection alive after shifting/indenting
vim.keymap.set('v', '<', '<gv', { noremap = true, silent = true })
vim.keymap.set('v', '>', '>gv', { noremap = true, silent = true })
vim.cmd('syntax on')

-- Global Indentation Settings (2-space indentation)
vim.opt.tabstop = 2      -- Number of spaces a tab character represents on screen
vim.opt.shiftwidth = 2   -- Number of spaces used for each step of auto-indentation
vim.opt.softtabstop = 2  -- Number of spaces a tab counts for while performing editing ops
vim.opt.expandtab = true -- Convert all newly inserted tabs into spaces automatically
vim.opt.termguicolors = true

-- Bootstrap lazy.nvim plugin manager (FIXED: Complete repository destination added)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com", "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load plugins directly
require("lazy").setup({

  -- Install Tokyo Night Theme
  { "folke/tokyonight.nvim", lazy = false, priority = 1000 },

  -- Install Catppuccin Theme
  { "catppuccin/nvim", name = "catppuccin", lazy = false, priority = 1000 },

  -- Modern C/C++ Syntax Highlighting via Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.config").setup({
        ensure_installed = { "c", "cpp", "vim", "lua" },
        highlight = { enable = true },
      })
    end,
  },

  -- LSP Configuration using native 0.12 client mechanics
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "hrsh7th/nvim-cmp",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- Unified config and command arguments mapping schema
      vim.lsp.config('clangd', {
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--header-insertion=iwyu",
          "--completion-style=detailed",
          "--function-arg-placeholders",
          "--fallback-style=llvm"
        },
        filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda', 'proto' },
        root_markers = { '.git', 'compile_commands.json', 'compile_flags.txt' },
        capabilities = capabilities,
      })

      -- Enable the server so it automatically starts when you open C/C++ files
      vim.lsp.enable('clangd')

      -- Keybindings for navigation and code actions via modern LspAttach engine
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf }
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          -- FIXED: Added missing vim.keymap.set syntax wrapper
          vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
          vim.keymap.set("n", "<leader>f", function() vim.lsp.buf.format { async = true } end, opts)
        end,
      })
    end,
  },

  -- Autocompletion UI Engine Configuration
  {
    "hrsh7th/nvim-cmp",
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),    -- Scroll down items
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),  -- Scroll up items
        }),
        sources = cmp.config.sources({
          { name = "nvim-lsp" },
        }),
      })
    end,
  },
})

-- Apply Color Scheme and Highlight Groups
vim.cmd([[colorscheme tokyonight-night]])

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "*",
  callback = function()
    -- 1. Standard C Keywords (if, while, return, int) -> Hot Pink
    vim.api.nvim_set_hl(0, "@keyword", { fg = "#ff007f", italic = true })

    -- 2. Standard Library Functions (printf, scanf, malloc) -> Bright Cyan
    vim.api.nvim_set_hl(0, "@function.builtin", { fg = "#00f0ff", bold = true })

    -- 3. Custom Functions -> Neon Green
    vim.api.nvim_set_hl(0, "@function", { fg = "#39ff14", bold = false })
    vim.api.nvim_set_hl(0, "@function.call", { fg = "#39ff14", bold = false })
  end,
})

