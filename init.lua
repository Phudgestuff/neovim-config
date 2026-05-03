-- Set leader to space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic Options
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.number = true
vim.opt.cursorline = true
vim.opt.termguicolors = true

-- Column limit bar
vim.opt.colorcolumn = "80"
vim.api.nvim_set_hl(0, 'ColorColumn', { bg = '#262626' })

-- =========================================================================
-- LAZY.NVIM BOOTSTRAP
-- =========================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy"
if not vim.loop.fs_stat(lazypath) then
  print("Installing lazy.nvim...")
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- =========================================================================
-- PLUGIN DEFINITIONS & CONFIGURATION
-- =========================================================================
require("lazy").setup({
    "folke/lazy.nvim",

    -- Treesitter: Logic moved here to ensure it loads for other plugins
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            require('nvim-treesitter.configs').setup({
                ensure_installed = {"c", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline", "rust", "java", "javascript", "typescript"},
                highlight = {
                    enable = true,
                    additional_vim_regex_highlighting = false,
                },
            })
        end
    },

    { "akinsho/bufferline.nvim", version = "*", dependencies = 'nvim-tree/nvim-web-devicons' },

    {
        "famiu/bufdelete.nvim",
        config = function()
            -- ?
        end
    },

    {
        "echasnovski/mini.pairs",
        config = function()
            require("mini.pairs").setup({})
        end,
    },

    {
        "nvim-treesitter/nvim-ts-autotag",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        event = "InsertEnter",
        config = function()
            require("nvim-ts-autotag").setup()
        end,
    },

    {
        "navarasu/onedark.nvim",
        priority = 1000,
        config = function()
            require('onedark').setup { style = 'darker' }
            require('onedark').load()
        end
    },

    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("nvim-tree").setup({
                sync_root_with_cwd = true,
                respect_buf_cwd = true,
                update_focused_file = {
                    enable = true,
                    update_root = true,
                },
                view = {
                    width = 30,
                    side = "left",
                },
            })
            vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { desc = 'Toggle Explorer' })
        end,
    },

    {
        "folke/todo-comments.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            require("todo-comments").setup({
                signs = true,
                keywords = {
                    FIX = { icon = " ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
                    TODO = { icon = " ", color = "info" },
                    HACK = { icon = " ", color = "warning" },
                    WARN = { icon = " ", color = "warning", alt = { "WARNING", "XXX" } },
                    PERF = { icon = " ", color = "default", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
                    NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
                    TEST = { icon = "⏲ ", color = "test", alt = { "TESTING", "PASSED", "FAILED" } },
                },
                highlight = {
                    multiline = true,
                    multiline_pattern = "^[ ]*//",
                    keyword = "wide",
                    after = "fg",
                    pattern = [[<(KEYWORDS)\s*:]], -- Removed leading .* for better reliability
                    comments_only = true,
                },
            })
        end
    },
})

-- =========================================================================
-- ADDITIONAL KEYMAPS & AUTOCOMMANDS
-- =========================================================================

-- Bufferline Setup & Binds
require("bufferline").setup{}
vim.keymap.set('n', '<S-l>', '<Cmd>BufferLineCycleNext<CR>', { desc = 'Bufferline: Next Buffer' })
vim.keymap.set('n', '<S-h>', '<Cmd>BufferLineCyclePrev<CR>', { desc = 'Bufferline: Previous Buffer' })
vim.keymap.set('n', '<S-q>', '<Cmd>Bdelete<CR>', { desc = 'Close current Buffer' })

-- Quick Save/Quit Commands
vim.api.nvim_create_user_command('W', 'w', {})
vim.api.nvim_create_user_command('Wq', 'wq', {})
vim.api.nvim_create_user_command('WQ', 'wq', {})
vim.api.nvim_create_user_command('Q', 'q', {})

-- Nvim-Tree Autocommands
local function open_nvim_tree(data)
  local real_file = vim.fn.filereadable(data.file) == 1
  local no_name = data.file == "" and vim.bo.buftype == ""
  if not (real_file or no_name) then return end
  require("nvim-tree.api").tree.toggle({ focus = false, find_file = true })
end

vim.api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree })

-- Auto-close NvimTree if it's the last window
vim.api.nvim_create_autocmd("BufEnter", {
  group = vim.api.nvim_create_augroup("NvimTreeClose", { clear = true }),
  pattern = "NvimTree_*",
  callback = function()
    local layout = vim.api.nvim_list_tabpages()
    if #layout > 1 then return end
    local wins = vim.api.nvim_tabpage_list_wins(layout[1])
    if #wins == 1 then
      local winid = wins[1]
      local bufid = vim.api.nvim_win_get_buf(winid)
      local bufname = vim.api.nvim_buf_get_name(bufid)
      if bufname:match("NvimTree_") then
        vim.cmd("quit")
      end
    end
  end
})
