" =============================================================================
" Neovim Configuration for Development
" =============================================================================

" Basic Settings
set number
set tabstop=4
set shiftwidth=4
set expandtab
set smartindent
set wrap
set smartcase
set noswapfile
set nobackup
set undodir=~/.vim/undodir
set undofile
set incsearch
set scrolloff=8
set signcolumn=yes
set colorcolumn=80
set mouse=a
set clipboard=unnamedplus
set completeopt=menuone,noinsert,noselect
set shortmess+=c
set updatetime=300
set termguicolors

" Enable syntax highlighting
syntax enable
filetype on
filetype plugin on
filetype indent on

" Plugin Management with vim-plug
call plug#begin('~/.vim/plugged')

" LSP and Autocompletion
Plug 'neovim/nvim-lspconfig'
Plug 'hrsh7th/nvim-cmp'
Plug 'hrsh7th/cmp-nvim-lsp'
Plug 'hrsh7th/cmp-buffer'
Plug 'hrsh7th/cmp-path'
Plug 'hrsh7th/cmp-cmdline'
Plug 'L3MON4D3/LuaSnip'
Plug 'saadparwaiz1/cmp_luasnip'

" Language specific
Plug 'rust-lang/rust.vim'
Plug 'simrat39/rust-tools.nvim'
Plug 'psf/black', { 'branch': 'stable' }
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'}

" File Explorer and Fuzzy Finder
Plug 'nvim-tree/nvim-tree.lua'
Plug 'nvim-tree/nvim-web-devicons'
Plug 'nvim-telescope/telescope.nvim', { 'tag': '0.1.4' }
Plug 'nvim-lua/plenary.nvim'
Plug 'nvim-telescope/telescope-fzf-native.nvim', { 'do': 'make' }

" Git Integration
Plug 'lewis6991/gitsigns.nvim'
Plug 'tpope/vim-fugitive'

" Status Line and Themes
Plug 'nvim-tree/nvim-web-devicons' " Load icons before bufferline
Plug 'akinsho/bufferline.nvim', { 'tag': '*' }
Plug 'nvim-lualine/lualine.nvim'
Plug 'folke/tokyonight.nvim'
Plug 'catppuccin/nvim', { 'as': 'catppuccin' }

" Productivity
Plug 'windwp/nvim-autopairs'
Plug 'tpope/vim-surround'
Plug 'tpope/vim-commentary'
Plug 'folke/which-key.nvim'
Plug 'akinsho/toggleterm.nvim', {'tag' : '*'}
Plug 'folke/trouble.nvim'

" Code Quality
Plug 'mfussenegger/nvim-lint'
Plug 'stevearc/conform.nvim'

call plug#end()

" Theme Configuration
colorscheme tokyonight-night

" Key Mappings
let mapleader = " "

" Basic mappings
nnoremap <leader>pv :NvimTreeToggle<CR>
nnoremap <leader>ff <cmd>Telescope find_files<cr>
nnoremap <leader>fg <cmd>Telescope live_grep<cr>
nnoremap <leader>fb <cmd>Telescope buffers<cr>
nnoremap <leader>fh <cmd>Telescope help_tags<cr>
nnoremap <leader>tt :ToggleTerm<CR>
nnoremap <leader>bc :bdelete<CR>
nnoremap <leader>br :BufferCloseRight<CR>
nnoremap <leader>p :set paste!<CR>

" LSP mappings
nnoremap <silent> gd <cmd>lua vim.lsp.buf.definition()<CR>
nnoremap <silent> gD <cmd>lua vim.lsp.buf.declaration()<CR>
nnoremap <silent> gr <cmd>lua vim.lsp.buf.references()<CR>
nnoremap <silent> gi <cmd>lua vim.lsp.buf.implementation()<CR>
nnoremap <silent> K <cmd>lua vim.lsp.buf.hover()<CR>
nnoremap <silent> <C-k> <cmd>lua vim.lsp.buf.signature_help()<CR>
nnoremap <silent> <leader>rn <cmd>lua vim.lsp.buf.rename()<CR>
nnoremap <silent> <leader>ca <cmd>lua vim.lsp.buf.code_action()<CR>
nnoremap <silent> <leader>e <cmd>lua vim.diagnostic.open_float()<CR>
nnoremap <silent> [d <cmd>lua vim.diagnostic.goto_prev()<CR>
nnoremap <silent> ]d <cmd>lua vim.diagnostic.goto_next()<CR>

" Lua Configuration
lua << EOF
-- LSP Configuration
local lspconfig = require('lspconfig')
local capabilities = require('cmp_nvim_lsp').default_capabilities()

-- Rust LSP
lspconfig.rust_analyzer.setup({
    capabilities = capabilities,
    settings = {
        ["rust-analyzer"] = {
            checkOnSave = {
                command = "cargo clippy"
            },
        }
    }
})

-- Python LSP
lspconfig.pyright.setup({
    capabilities = capabilities,
})

-- Other LSPs
lspconfig.ts_ls.setup({ capabilities = capabilities })
lspconfig.lua_ls.setup({
    capabilities = capabilities,
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = { globals = {'vim'} },
            workspace = { library = vim.api.nvim_get_runtime_file("", true) },
            telemetry = { enable = false },
        },
    },
})

-- Completion Configuration
local cmp = require'cmp'
local luasnip = require'luasnip'

cmp.setup({
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },
    mapping = cmp.mapping.preset.insert({
        ['<C-b>'] = cmp.mapping.scroll_docs(-4),
        ['<C-f>'] = cmp.mapping.scroll_docs(4),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<C-e>'] = cmp.mapping.abort(),
        ['<CR>'] = cmp.mapping.confirm({ select = true }),
        ['<Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
                luasnip.expand_or_jump()
            else
                fallback()
            end
        end, { 'i', 's' }),
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
                cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
                luasnip.jump(-1)
            else
                fallback()
            end
        end, { 'i', 's' }),
    }),
    sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'luasnip' },
    }, {
        { name = 'buffer' },
        { name = 'path' },
    })
})

-- Treesitter Configuration - MUST be loaded after colorscheme
require'nvim-treesitter.configs'.setup {
    ensure_installed = { "rust", "python", "lua", "vim", "vimdoc", "javascript", "typescript", "json", "yaml", "toml" },
    sync_install = false,
    auto_install = true,
    highlight = {
        enable = true,
        additional_vim_regex_highlighting = false,
    },
    indent = {
        enable = true,
    },
}

-- Simple approach: force TreeSitter for Rust files
vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
    pattern = "*.rs",
    callback = function()
        vim.bo.filetype = "rust"
        vim.schedule(function()
            if vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] then
                vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()]:destroy()
            end
            vim.treesitter.start(vim.api.nvim_get_current_buf(), "rust")
        end)
    end,
})

-- Force TreeSitter colors after colorscheme loads
vim.schedule(function()
    vim.api.nvim_set_hl(0, "@keyword", { fg = "#f7768e", bold = true })
    vim.api.nvim_set_hl(0, "@keyword.function", { fg = "#bb9af7", bold = true })
    vim.api.nvim_set_hl(0, "@type", { fg = "#2ac3de" })
    vim.api.nvim_set_hl(0, "@type.builtin", { fg = "#7dcfff" })
    vim.api.nvim_set_hl(0, "@function", { fg = "#7aa2f7" })
    vim.api.nvim_set_hl(0, "@function.builtin", { fg = "#9d7cd8" })
    vim.api.nvim_set_hl(0, "@string", { fg = "#9ece6a" })
    vim.api.nvim_set_hl(0, "@comment", { fg = "#565f89", italic = true })
    vim.api.nvim_set_hl(0, "@variable", { fg = "#c0caf5" })
    vim.api.nvim_set_hl(0, "@constant", { fg = "#ff9e64" })
    vim.api.nvim_set_hl(0, "@number", { fg = "#ff9e64" })
    vim.api.nvim_set_hl(0, "@operator", { fg = "#89ddff" })
    vim.api.nvim_set_hl(0, "@punctuation", { fg = "#a9b1d6" })
    vim.api.nvim_set_hl(0, "@attribute", { fg = "#bb9af7" })
    vim.api.nvim_set_hl(0, "@namespace", { fg = "#7dcfff" })
end)

-- File Explorer Configuration
require("nvim-tree").setup({
    sort_by = "name",
    view = {
        adaptive_size = false,
        centralize_selection = false,
        width = 30,
        side = "left",
        preserve_window_proportions = false,
        number = false,
        relativenumber = false,
        signcolumn = "yes",
    },
    filters = {
        dotfiles = false,
        custom = {},
        exclude = {},
    },
    disable_netrw = true,
    hijack_netrw = true,
    hijack_cursor = false,
    hijack_unnamed_buffer_when_opening = false,
    update_cwd = true,
    update_focused_file = {
        enable = false,
        update_cwd = false,
        ignore_list = {},
    },
    system_open = {
        cmd = "",
        args = {},
    },
    diagnostics = {
        enable = false,
    },
    git = {
        enable = true,
        ignore = true,
        show_on_dirs = true,
        timeout = 400,
    },
    actions = {
        use_system_clipboard = true,
        change_dir = {
            enable = true,
            global = false,
            restrict_above_cwd = false,
        },
        open_file = {
            quit_on_open = false,
            resize_window = true,
            window_picker = {
                enable = true,
                chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890",
                exclude = {
                    filetype = { "notify", "packer", "qf", "diff", "fugitive", "fugitiveblame" },
                    buftype = { "nofile", "terminal", "help" },
                },
            },
        },
        remove_file = {
            close_window = true,
        },
    },
    renderer = {
        add_trailing = true,
        group_empty = false,
        highlight_git = false,
        full_name = false,
        highlight_opened_files = "none",
        root_folder_modifier = ":~",
        indent_width = 2,
        indent_markers = {
            enable = false,
            inline_arrows = true,
            icons = {
                corner = "└",
                edge = "│",
                item = "│",
                none = " ",
            },
        },
        icons = {
            webdev_colors = true,
            git_placement = "before",
            padding = " ",
            symlink_arrow = " ➛ ",
            show = {
                file = true,
                folder = true,
                folder_arrow = true,
                git = true,
            },
            glyphs = {
                default = "",
                symlink = "",
                bookmark = "",
                folder = {
                    arrow_closed = "",
                    arrow_open = "",
                    default = "",
                    open = "",
                    empty = "",
                    empty_open = "",
                    symlink = "",
                    symlink_open = "",
                },
                git = {
                    unstaged = "✗",
                    staged = "✓",
                    unmerged = "",
                    renamed = "➜",
                    untracked = "★",
                    deleted = "",
                    ignored = "◌",
                },
            },
        },
        special_files = { "Cargo.toml", "Makefile", "README.md", "readme.md" },
        symlink_destination = true,
    },
})

-- Telescope Configuration
require('telescope').setup{
    defaults = {
        mappings = {
            i = {
                ["<C-h>"] = "which_key"
            }
        }
    },
    extensions = {
        fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = "smart_case",
        }
    }
}
require('telescope').load_extension('fzf')

-- Bufferline (Tabs) Configuration
require('bufferline').setup({
    options = {
        mode = "buffers",
        separator_style = 'thin',
        show_buffer_close_icons = true,
        show_close_icon = true,
    }
})

-- Status Line Configuration
require('lualine').setup {
    options = {
        theme = 'tokyonight'
    },
    sections = {
        lualine_a = {'mode'},
        lualine_b = {'branch', 'diff', 'diagnostics'},
        lualine_c = {'filename'},
        lualine_x = {'encoding', 'fileformat', 'filetype'},
        lualine_y = {'progress'},
        lualine_z = {'location'}
    },
}

-- Git Signs Configuration
require('gitsigns').setup()

-- Autopairs Configuration
require("nvim-autopairs").setup {}

-- Which Key Configuration
require("which-key").setup {}

-- Terminal Configuration
require("toggleterm").setup{
    size = 20,
    open_mapping = [[<c-\>]],
    hide_numbers = true,
    shade_terminals = true,
    shading_factor = 2,
    start_in_insert = true,
    insert_mappings = true,
    persist_size = true,
    direction = "horizontal",
    close_on_exit = true,
    shell = vim.o.shell,
}

-- Trouble Configuration
require("trouble").setup {}

-- Rust Tools Configuration
require('rust-tools').setup({
    server = {
        capabilities = capabilities,
    }
})

-- Formatter Configuration
require("conform").setup({
    formatters_by_ft = {
        python = { "black" },
        rust = { "rustfmt" },
        lua = { "stylua" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        json = { "prettier" },
        yaml = { "prettier" },
    },
    format_on_save = {
        timeout_ms = 500,
        lsp_fallback = true,
    },
})

-- Linter Configuration
require('lint').linters_by_ft = {
    python = {'flake8'},
    javascript = {'eslint'},
    typescript = {'eslint'},
}

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
    callback = function()
        require("lint").try_lint()
    end,
})

EOF
