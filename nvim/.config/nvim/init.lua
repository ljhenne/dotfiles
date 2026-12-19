-- =====================================================================
-- 1. LEADER KEY
-- =====================================================================
-- Set <space> as the leader key. This must happen before any plugins
-- are loaded. The leader key is your primary prefix for custom commands.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- =====================================================================
-- 2. LINE NUMBERS
-- =====================================================================
-- Show the absolute line number of the current line
vim.opt.number = true
-- Show relative line numbers for all other lines (crucial for Vim movement)
-- This lets you look up and type `5k` to jump exactly 5 lines up.
vim.opt.relativenumber = true

-- =====================================================================
-- 3. TABS & INDENTATION (Python-focused)
-- =====================================================================
-- Insert 4 spaces for a tab (PEP 8 standard for Python)
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
-- Convert tab presses to spaces
vim.opt.expandtab = true

-- =====================================================================
-- 4. CLIPBOARD
-- =====================================================================
-- Sync Neovim's clipboard with your operating system's clipboard.
-- This allows you to use `y` (yank) to copy into your OS clipboard,
-- and `p` (put) to paste from other applications.
vim.opt.clipboard = "unnamedplus"

-- =====================================================================
-- 5. SEARCH & UI TWEAKS
-- =====================================================================
-- Ignore case when searching, unless you type a capital letter
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Always show the signcolumn (the gutter on the left).
-- This prevents the text from shifting left and right when error icons appear.
vim.opt.signcolumn = "yes"

-- =====================================================================
-- 6. PACKAGE MANAGER BOOTSTRAP (lazy.nvim)
-- =====================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- Check if lazy exists, clone it silently if it doesn't
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end

-- Add it to Neovim's runtime path
vim.opt.rtp:prepend(lazypath)

-- =====================================================================
-- 7. LOAD PLUGINS
-- =====================================================================
require("lazy").setup({

    -- Plugin 1: Treesitter (Modern API)
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").setup()
            require("nvim-treesitter").install({
                "python",
                "go",
                "typescript",
                "lua",
                "vim",
                "vimdoc",
                "markdown",
                "markdown_inline"
            })
        end,
    },

    {
        'nvim-telescope/telescope.nvim',
        branch = '0.1.x',
        dependencies = { 'nvim-lua/plenary.nvim' },
        config = function()
            local builtin = require('telescope.builtin')

            -- Press Space + f + f to find files
            vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })

            -- Press Space + f + g to search text inside files
            vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })

            -- Press Space + f + b to view open buffers
            vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })

            -- Press Space + f + h to search Neovim's help docs
            vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })
        end
    },

    {
        "nvim-tree/nvim-web-devicons",
        lazy = true,
    },

    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("lualine").setup({
                options = {
                    theme = "auto",      -- Automatically matches your Mocha theme
                    globalstatus = true, -- Keeps one statusline at the bottom instead of one per split pane
                }
            })
        end,
    },

    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        config = function()
            require("catppuccin").setup({
                flavour = "mocha", -- latte, frappe, macchiato, mocha
                transparent_background = false,
                integrations = {
                    cmp = true,
                    gitsigns = true,
                    nvimtree = true,
                    treesitter = true,
                    telescope = true,
                },
            })

            -- Apply the colorscheme
            vim.cmd.colorscheme("catppuccin")
        end,
    },

    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            -- Disable netrw (Neovim's clunky built-in file explorer) to prevent conflicts
            vim.g.loaded_netrw = 1
            vim.g.loaded_netrwPlugin = 1

            -- Only enable git integration when inside a Git repository, and give
            -- git commands enough timeout headroom to avoid nil wait() results on
            -- slow filesystems (nvim-tree/git/utils.lua:29).
            local in_git_repo = vim.fs.find(".git", { path = vim.fn.getcwd(), upward = true })[1] ~= nil

            require("nvim-tree").setup({
                git = {
                    enable = in_git_repo,
                    show_on_dirs = true,
                    timeout = 2000,
                },
                renderer = {
                    highlight_git = "all",

                    icons = {
                        show = {
                            git = true,
                        },
                        glyphs = {
                            git = {
                                unstaged  = "󰜎",
                                staged    = "󰄲",
                                unmerged  = "",
                                renamed   = "➜",
                                untracked = "★",
                                deleted   = "",
                                ignored   = "◌",
                            },
                        },
                    },
                },
                view = {
                    width = {
                        min = 30,
                        max = 60,
                        padding = 1,
                    },
                    side = "left",
                },
            })

            -- Press Space + e to toggle the file explorer sidebar
            vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { desc = 'Toggle NvimTree' })

            -- Apply the visual styling rules down here (after setup)
            vim.api.nvim_set_hl(0, "NvimTreeGitIgnored", { link = "Comment" })
            vim.api.nvim_set_hl(0, "NvimTreeGitIgnoredIcon", { link = "Comment" })
        end,
    },

    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
        },
        config = function()
            -- 1. Initialize Mason
            require("mason").setup()

            -- (Mason configuration is handled below after all plugins are loaded)

            -- 3. Set up keyboard shortcuts for LSP features
            -- Press 'K' to see documentation for the word under your cursor
            vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'Hover Documentation' })

            -- Press 'gd' to jump to definition, or open references dialog if already on definition
            vim.keymap.set('n', 'gd', function()
                local current_bufnr = vim.api.nvim_get_current_buf()
                local current_win = vim.api.nvim_get_current_win()
                local current_cursor = vim.api.nvim_win_get_cursor(current_win)
                local current_file = vim.api.nvim_buf_get_name(current_bufnr)

                vim.lsp.buf.definition({
                    on_list = function(options)
                        local items = options.items
                        if not items or #items == 0 then
                            return
                        end

                        local at_definition = false
                        for _, item in ipairs(items) do
                            local item_file = item.filename or (item.bufnr and vim.api.nvim_buf_get_name(item.bufnr))
                            local same_file = item_file and (vim.fs.normalize(item_file) == vim.fs.normalize(current_file))
                            if same_file then
                                local start_lnum = item.lnum
                                local end_lnum = item.end_lnum or item.lnum
                                if current_cursor[1] >= start_lnum and current_cursor[1] <= end_lnum then
                                    at_definition = true
                                    break
                                end
                            end
                        end

                        if at_definition then
                            require('telescope.builtin').lsp_references()
                        else
                            if #items == 1 then
                                local item = items[1]
                                local b = item.bufnr or vim.fn.bufadd(item.filename)

                                -- Save position in jumplist and tagstack
                                vim.cmd("normal! m'")
                                local from = vim.fn.getpos('.')
                                from[1] = current_bufnr
                                local tagstack = { { tagname = vim.fn.expand('<cword>'), from = from } }
                                vim.fn.settagstack(vim.fn.win_getid(current_win), { items = tagstack }, 't')

                                vim.bo[b].buflisted = true
                                vim.api.nvim_win_set_buf(current_win, b)
                                vim.api.nvim_win_set_cursor(current_win, { item.lnum, item.col - 1 })
                                vim.cmd('normal! zv')
                            else
                                require('telescope.builtin').lsp_definitions()
                            end
                        end
                    end,
                })
            end, { desc = 'Go to Definition / References' })

            -- Press Space + c + a to see available "Code Actions" (like quick fixes)
            vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code Action' })

            -- Press Space + r + n to rename a variable across your whole file
            vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = 'Rename Variable' })
        end,
    },

    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",     -- LSP completions
            "hrsh7th/cmp-buffer",       -- Buffer completions (words in current file)
            "hrsh7th/cmp-path",         -- File path completions
            "L3MON4D3/LuaSnip",         -- Snippet engine (required by cmp)
            "saadparwaiz1/cmp_luasnip", -- Snippet completions
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body) -- How cmp triggers snippets
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ['<C-Space>'] = cmp.mapping.complete(),            -- Manually trigger menu
                    ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Enter accepts selection
                    ['<Tab>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                    ['<S-Tab>'] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                }),
                sources = cmp.config.sources({
                    { name = 'nvim_lsp' }, -- Prioritize LSP
                    { name = 'luasnip' },  -- Then snippets
                }, {
                    { name = 'buffer' },   -- Then text in the file
                    { name = 'path' },     -- Then file paths
                })
            })
        end
    },

    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            -- Leave this empty to use the default layouts and settings
        },
    },

    {
        "stevearc/conform.nvim",
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    python = { "isort", "black" },
                },
                format_on_save = {
                    timeout_ms = 3000,
                    lsp_fallback = true,
                },
            })
        end,
    },

    {
        "folke/zen-mode.nvim",
        cmd = "ZenMode", -- Only load the plugin when we execute :ZenMode
        opts = {
            window = {
                backdrop = 0.95,            -- Shade the backdrop (1 turns off shading)
                width = 85,                 -- Width of the centered Zen window (80-90 is ideal for prose)
                height = 1,                 -- Take up full window height (percentage <= 1)
                options = {
                    signcolumn = "no",      -- Hide signcolumn (git signs, etc)
                    number = false,         -- Hide line numbers
                    relativenumber = false, -- Hide relative numbers
                    cursorline = false,     -- Hide the highlight under cursor line
                },
            },
            plugins = {
                -- Disable active options that might clutter the viewport
                gitsigns = { enabled = false },
                tmux = { enabled = false }, -- Hide tmux status bar if active
            },
        },
        keys = {
            -- Keymap: Press <leader>z to toggle ZenMode on/off
            { "<leader>z", "<cmd>ZenMode<cr>", desc = "Toggle Zen Mode" },
        },
    },
})

require("mason-lspconfig").setup({
    ensure_installed = {
        "cssls",
        "html",
        "emmet_ls",
        "lua_ls",
        "pyright",
        "sqlls",
        "ts_ls"
    },
    handlers = {
        -- This default handler attaches to all installed servers
        function(server_name)
            require("lspconfig")[server_name].setup({
                -- This line connects the LSP to nvim-cmp
                capabilities = require('cmp_nvim_lsp').default_capabilities()
            })
        end,
        ["lua_ls"] = function()
            require("lspconfig").lua_ls.setup({
                capabilities = require('cmp_nvim_lsp').default_capabilities(),
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim" },
                        },
                    },
                },
            })
        end,
    }
})

-- Tell Neovim's native core to take over highlighting
vim.api.nvim_create_autocmd("FileType", {
    -- Run this automatically when opening any of these file types
    pattern = { "python", "go", "typescript", "lua", "vim", "help" },
    callback = function()
        -- Start native Treesitter highlighting (pcall prevents crashes if a parser is missing)
        pcall(vim.treesitter.start)
    end,
})

-- LSP Diagnostic Keymaps
vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Show line diagnostics' })
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Go to previous error/warning' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Go to next error/warning' })

-- Resize windows using Alt + hjkl keys
vim.keymap.set('n', '<A-k>', ':resize +2<CR>', { desc = 'Increase window height' })
vim.keymap.set('n', '<A-j>', ':resize -2<CR>', { desc = 'Decrease window height' })
vim.keymap.set('n', '<A-h>', ':vertical resize -2<CR>', { desc = 'Decrease window width' })
vim.keymap.set('n', '<A-l>', ':vertical resize +2<CR>', { desc = 'Increase window width' })

-- Split behavior
vim.opt.splitright = true -- Vertically split windows open to the right
vim.opt.splitbelow = true -- Horizontally split windows open below

-- Configure NeoVim to use OSC 52 for system clipboard integration
local function paste()
    return {
        vim.fn.split(vim.fn.getreg(""), "\n"),
        vim.fn.getregtype(""),
    }
end

vim.g.clipboard = {
    name = "OSC 52",
    copy = {
        ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
        ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
        -- Note: Pasting FROM system clipboard over SSH via OSC 52 is heavily restricted
        -- by most terminals for security reasons, so this fallback reads from NeoVim's register.
        ["+"] = paste,
        ["*"] = paste,
    },
}

-- Sync NeoVim's default yanks directly to the system clipboard
vim.opt.clipboard:append { 'unnamed', 'unnamedplus' }
