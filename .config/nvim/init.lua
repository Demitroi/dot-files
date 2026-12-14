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
-- vim.cmd.colorscheme 'retrobox' -- Me gusta, pero tiene un no se que
-- vim.cmd.colorscheme 'unokai' -- Prometedor pero los hover son horribles

vim.cmd.colorscheme('retrobox')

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

-- Borders
vim.opt.winborder = 'single'
vim.opt.pumborder = 'single'

-- Set <Space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Clear highlights by pressing <Esc> key
vim.keymap.set('n', '<Esc>', '<Cmd>:nohlsearch<CR>')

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

-- Lsp keymaps
vim.keymap.set('n', 'grf', vim.lsp.buf.format)
vim.keymap.set('n', 'grh', vim.lsp.buf.document_highlight)
vim.keymap.set('i', '<C-Space>', '<C-x><C-o>', { noremap = true, silent = true })

-- Enable diagnostic virtual lines
-- See: https://neovim.io/doc/user/diagnostic.html#vim.diagnostic.config()
vim.diagnostic.config({ virtual_text = true})

-- Simply open netrw in the current file's directory
vim.keymap.set('n', '-', ':edit %:h<CR>', { silent = true })

-- Plugins section
-- Install and load plugins using Neovim's native package manager
vim.pack.add({
    -- Gitsigns
    'https://github.com/lewis6991/gitsigns.nvim',

    -- LSP Config
    'https://github.com/neovim/nvim-lspconfig',
})

-- Gitsigns Configuration & Keymaps
require('gitsigns').setup()

-- Git keymaps
vim.keymap.set('n', '<Leader>gd', '<Cmd>Gitsigns preview_hunk<CR>', { desc = 'Git preview hunk' })
vim.keymap.set('n', '[g', '<Cmd>Gitsigns prev_hunk<CR>', { desc = 'Git previous hunk' })
vim.keymap.set('n', ']g', '<Cmd>Gitsigns next_hunk<CR>', { desc = 'Git next hunk' })
vim.keymap.set('n', '<Leader>gr', '<Cmd>Gitsigns reset_hunk<CR>', { desc = 'Git reset hunk' })
vim.keymap.set('n', '<Leader>gb', '<Cmd>Gitsigns blame_line<CR>', { desc = 'Git blame line' })


-- https://github.com/eclipse-jdtls/eclipse.jdt.ls
-- https://download.eclipse.org/jdtls/milestones
vim.lsp.enable('jdtls')

-- https://github.com/golang/tools/tree/master/gopls
-- https://go.dev/gopls/
vim.lsp.enable('gopls')

-- https://github.com/angular/angular/tree/main/vscode-ng-language-service
-- https://angular.dev/tools/language-service
-- https://www.npmjs.com/package/@angular/language-server
vim.lsp.enable('angularls')

-- https://github.com/typescript-language-server/typescript-language-server
-- https://www.npmjs.com/package/typescript-language-server
vim.lsp.enable('ts_ls')

-- https://github.com/microsoft/pyright
-- https://microsoft.github.io/pyright/#/
-- https://www.npmjs.com/package/pyright
vim.lsp.enable('pyright')

-- Highlight references on LspAttach
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)

        -- Disable lsp syntax highlight
        local lsp = vim.lsp.get_client_by_id(event.data.client_id)
        if lsp then lsp.server_capabilities.semanticTokensProvider = nil end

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

