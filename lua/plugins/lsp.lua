return {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
        'saghen/blink.cmp',
        { 'mason-org/mason.nvim',          event = 'VimEnter', config = true },
        { 'mason-org/mason-lspconfig.nvim' },
        {
            'j-hui/fidget.nvim',
            event = 'LspAttach',
            opts = {
                progress = {
                    suppress_on_insert = true,
                    display = {
                        done_ttl = 0,
                    },
                },
            },
        },
        { 'b0o/schemastore.nvim' },
        'folke/lazydev.nvim',
    },
    config = function()
        -- Keymaps
        local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { desc = 'LSP: ' .. desc })
        end

        local telescope = require 'telescope.builtin'
        map('gd', telescope.lsp_definitions, 'Go to definition')
        map('gr', telescope.lsp_references, 'Go to references')
        map('gI', telescope.lsp_implementations, 'Go to implementation')
        map('gtt', vim.lsp.buf.type_definition, 'Go to Type Definition')
        map('<leader>D', telescope.lsp_type_definitions, 'Type definition')
        map('<leader>ds', telescope.lsp_document_symbols, 'Document symbols')
        map('<leader>ws', telescope.lsp_dynamic_workspace_symbols, 'Workspace symbols')
        map('<leader>ca', vim.lsp.buf.code_action, 'Code action')
        -- Wrapped so noice's override (applied later on VeryLazy) is picked up
        map('K', function() vim.lsp.buf.hover() end, 'Hover Documentation')
        map('gD', vim.lsp.buf.declaration, 'Go to declaration')

        -- Get capabilities
        local capabilities = require('blink.cmp').get_lsp_capabilities()
        -- Force UTF-8 for all servers
        capabilities.general = capabilities.general or {}
        capabilities.general.positionEncodings = { 'utf-8' }

        -- Python type checker: 'ty' or 'basedpyright' (both stay installed, only this one is enabled)
        local python_lsp = 'ty'

        -- Define server configurations
        local servers = {
            ty = {
                capabilities = capabilities,
                settings = {
                    ty = {
                        diagnosticMode = 'workspace',
                    },
                },
            },
            basedpyright = {
                capabilities = capabilities,
                settings = {
                    basedpyright = {
                        disableOrganizeImports = true,
                        analysis = {
                            diagnosticMode = 'workspace',
                        },
                    },
                },
            },
            ruff = {
                capabilities = capabilities,
                init_options = {
                    settings = { args = { '--select=ALL' } },
                },
            },
            gopls = {
                capabilities = capabilities,
                settings = {
                    gopls = {
                        analyses = { unusedparams = true },
                        staticcheck = true,
                        gofumpt = true,
                    },
                },
            },
            golangci_lint_ls = { capabilities = capabilities },
            terraformls = {
                capabilities = capabilities,
                -- Write terraform-ls's verbose stderr logging to its own file instead of lsp.log
                cmd = { 'terraform-ls', 'serve', '-log-file=/tmp/terraform-ls-{{pid}}.log' },
            },
            svelte = { capabilities = capabilities },
            lua_ls = {
                capabilities = capabilities,
                settings = {
                    Lua = {
                        runtime = { version = 'LuaJIT' },
                        workspace = {
                            checkThirdParty = false,
                            library = { vim.env.VIMRUNTIME },
                        },
                    },
                },
            },
            jsonls = {
                capabilities = capabilities,
                settings = {
                    json = {
                        schemas = require('schemastore').json.schemas(),
                        validate = { enable = true },
                    },
                },
            },
            yamlls = {
                capabilities = capabilities,
                settings = {
                    yaml = {
                        format = { enable = true },
                        hover = true,
                        completion = true,
                        validate = true,
                        schemaStore = { enable = false },
                        schemas = require('schemastore').yaml.schemas(),
                        customTags = {
                            '!fn',
                            '!And',
                            '!If',
                            '!Not',
                            '!Equals',
                            '!Or',
                            '!FindInMap sequence',
                            '!Base64',
                            '!Cidr',
                            '!Ref',
                            '!Ref Scalar',
                            '!Sub',
                            '!GetAtt',
                            '!GetAZs',
                            '!ImportValue',
                            '!Select',
                            '!Split',
                            '!Join sequence',
                        },
                    },
                },
            },
            bashls = { capabilities = capabilities },
            dockerls = { capabilities = capabilities },
            marksman = { capabilities = capabilities },
            typos_lsp = { capabilities = capabilities },
            html = { capabilities = capabilities },
        }

        -- Configure all servers
        for name, config in pairs(servers) do
            vim.lsp.config(name, config)
        end

        -- Auto-generate ensure_installed from configured servers
        require('mason-lspconfig').setup {
            ensure_installed = vim.tbl_keys(servers),
            -- Installed servers are enabled automatically, so exclude the unused Python one
            automatic_enable = {
                exclude = { python_lsp == 'ty' and 'basedpyright' or 'ty' },
            },
        }
    end,

    -- Restore removed Lsp commands
    vim.api.nvim_create_user_command('LspInfo', 'checkhealth vim.lsp', {
        desc = 'Show LSP Info',
    }),

    vim.api.nvim_create_user_command('LspLog', function(_)
        local state_path = vim.fn.stdpath 'state'
        local log_path = vim.fs.joinpath(state_path, 'lsp.log')

        vim.cmd(string.format('edit %s', log_path))
    end, {
        desc = 'Show LSP log',
    }),

    vim.api.nvim_create_user_command('LspRestart', 'lsp restart', {
        desc = 'Restart LSP',
    }),
}
