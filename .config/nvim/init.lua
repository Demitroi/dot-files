-- Show numbers and relative numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Ignore case when searching in lowercase and do not ignore when searching
-- witch capital cases.
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Use system clipboard
vim.schedule(function()
    vim.opt.clipboard = 'unnamedplus'
end)

-- vim.cmd.colorscheme 'default' -- Algo interesante
-- vim.cmd.colorscheme 'catppuccin' -- meh
-- vim.cmd.colorscheme 'desert' -- Buen candidato, pero...
-- vim.cmd.colorscheme 'habamax' -- Esta padre
-- vim.cmd.colorscheme 'lunaperche' -- Prometedor
-- vim.cmd.colorscheme 'quiet' -- No tan minimo!!

-- Show the cursorline
vim.opt.cursorline = true

-- Set list mode to show tabs and spaces
vim.opt.list = true

-- Minimal number of screen lines
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- No wrap
vim.opt.wrap = false
-- Linebreak
vim.opt.linebreak = true
-- Breakindent
vim.opt.breakindent = true

-- Set <Space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Buffer list
vim.keymap.set('n', '<Leader>bl', '<Cmd>:buffers<CR>')
-- Buffer delete
vim.keymap.set('n', '<Leader>bd', '<Cmd>:bdelete<CR>')
-- Open quickfix
vim.keymap.set('n', '<Leader>co', '<Cmd>:copen<CR>')
-- Open locationlist
vim.keymap.set('n', '<Leader>lo', '<Cmd>:lopen<CR>')
-- Clear highlights by pressing <Esc> key
vim.keymap.set('n', '<Esc>', '<Cmd>:nohlsearch<CR>')
-- Diagnostic quickfix show
vim.keymap.set('n', '<Leader>ds', vim.diagnostic.open_float)
-- Toggle wrap
vim.keymap.set('n', '<Leader>tw', '<Cmd>:set wrap!<CR>')
-- Toggle relative numbers
vim.keymap.set('n', '<Leader>tl', '<Cmd>:set rnu!<CR>')

-- Grep
vim.keymap.set('n', '<Leader>lg', ":lexpr system('grep -rin '''' ') | lopen")
vim.keymap.set('n', '<Leader>cg', ":cexpr system('grep -rin '''' ') | copen")

-- Find
vim.keymap.set('n', '<Leader>lf', ":lexpr system('find -iname '''' | awk ''{ print $0 \":1:*\" }''') | lopen")
vim.keymap.set('n', '<Leader>cf', ":cexpr system('find -iname '''' | awk ''{ print $0 \":1:*\" }''') | copen")

-- Git status
vim.keymap.set('n', '<Leader>ls', ":lexpr system('git status -s | awk '' { print $2 \":1:\" $1 } ''') | lopen")
vim.keymap.set('n', '<Leader>cs', ":cexpr system('git status -s | awk '' { print $2 \":1:\" $1 } ''') | copen")

-- Diagnostics
vim.keymap.set('n', '<leader>cd', vim.diagnostic.setqflist)
vim.keymap.set('n', '<leader>ld', vim.diagnostic.setloclist)

-- Move the focus between windows
vim.keymap.set('n', '<C-h>', '<C-w><C-h>')
vim.keymap.set('n', '<C-l>', '<C-w><C-l>')
vim.keymap.set('n', '<C-j>', '<C-w><C-j>')
vim.keymap.set('n', '<C-k>', '<C-w><C-k>')

-- Move windows
vim.keymap.set("n", "<C-S-h>", "<C-w>H")
vim.keymap.set("n", "<C-S-l>", "<C-w>L")
vim.keymap.set("n", "<C-S-j>", "<C-w>J")
vim.keymap.set("n", "<C-S-k>", "<C-w>K")

-- Create window splits
vim.keymap.set('n', '<Leader>hs', '<Cmd>:split<CR>')
vim.keymap.set('n', '<Leader>vs', '<Cmd>:vsplit<CR>')

-- Lsp keymaps
vim.keymap.set('n', 'grf', vim.lsp.buf.format)
vim.keymap.set('n', 'grh', vim.lsp.buf.document_highlight)

-- Enable diagnostic virtual lines
-- See: https://neovim.io/doc/user/diagnostic.html#vim.diagnostic.config()
vim.diagnostic.config({ virtual_text = true})

-- Simply open netrw in the current file's directory
vim.keymap.set('n', '-', ':edit %:h<CR>', { silent = true })

-- Plugins section
-- Install and load plugins using Neovim's native package manager
vim.pack.add({
    -- Colorscheme
    'https://github.com/idr4n/github-monochrome.nvim',

    -- Gitsigns
    'https://github.com/lewis6991/gitsigns.nvim',

    -- Mason & LSP Config
    'https://github.com/mason-org/mason.nvim',
    'https://github.com/neovim/nvim-lspconfig',
    'https://github.com/mason-org/mason-lspconfig.nvim',

    -- Completion & Snippets
    'https://github.com/rafamadriz/friendly-snippets',
    { src = 'https://github.com/Saghen/blink.cmp', version = 'v1' },
})

-- Colorscheme Configuration
require('github-monochrome').setup({
    styles = {
        comments = { italic = false }, -- Disable italics in comments
    },
})
vim.cmd.colorscheme('github-monochrome-zenbones')


-- Gitsigns Configuration & Keymaps
require('gitsigns').setup()
vim.cmd('Gitsigns toggle_current_line_blame')

-- Git keymaps
vim.keymap.set('n', '<Leader>gd', '<Cmd>Gitsigns preview_hunk<CR>', { desc = 'Git preview hunk' })
vim.keymap.set('n', '[g', '<Cmd>Gitsigns prev_hunk<CR>', { desc = 'Git previous hunk' })
vim.keymap.set('n', ']g', '<Cmd>Gitsigns next_hunk<CR>', { desc = 'Git next hunk' })
vim.keymap.set('n', '<Leader>gr', '<Cmd>Gitsigns reset_hunk<CR>', { desc = 'Git reset hunk' })
vim.keymap.set('n', '<Leader>gb', '<Cmd>Gitsigns blame_line<CR>', { desc = 'Git blame line' })


-- Mason & LSP Setup
require('mason').setup({})
require('mason-lspconfig').setup({
    ensure_installed = { 'cssls', 'jdtls', 'gopls', 'html', 'ts_ls', 'angularls',
                         'pyright', 'omnisharp' },
})

-- Highlight references on LspAttach
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
        local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
                return client:supports_method(method, bufnr)
            else
                return client.supports_method(method, { bufnr = bufnr })
            end
        end

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
                group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
                callback = function(event2)
                    vim.lsp.buf.clear_references()
                    vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
                end,
            })
        end
    end,
})


-- Blink.cmp Completion Configuration
require('blink.cmp').setup({
    keymap = {
        preset = 'default',
    },
    completion = {
        documentation = {
            auto_show = false,
        },
    },
    sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
    },
    fuzzy = {
        implementation = 'lua',
        sorts = {
            'exact',
            'score',
            'sort_text',
        },
    },
})
