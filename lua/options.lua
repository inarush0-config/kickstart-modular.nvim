-- Editor UI
vim.opt.number = true         -- Show line numbers
vim.opt.relativenumber = true -- Relative line numbers for better navigation
vim.opt.signcolumn = 'yes'    -- Always show the sign column
vim.opt.cursorline = true     -- Highlight the current line
vim.opt.colorcolumn = '80'    -- Highlight column 80 for line length indicator
vim.opt.showmode = false      -- Don't show mode (statusline handles it)
vim.opt.termguicolors = true  -- Enable true color support

-- Editing
vim.opt.expandtab = true       -- Use spaces instead of tabs
vim.opt.shiftwidth = 4         -- Number of spaces to use for (auto)indent
vim.opt.tabstop = 4            -- Number of spaces per tab
vim.opt.autoindent = true      -- Copy indent from current line when starting a new line
vim.opt.spelllang = 'en_us'    -- Set spell check language to US English
vim.opt.spell = true           -- Enable spell check
vim.opt.spelloptions = "camel" -- Skip camelCase and PascalCase
vim.opt.breakindent = true     -- Maintain indentation when wrapping lines

-- Search
vim.opt.ignorecase = true    -- Case insensitive searching
vim.opt.smartcase = true     -- Case-sensitive if search contains uppercase
vim.opt.hlsearch = true      -- Highlight search matches
vim.opt.inccommand = 'split' -- Live preview of search and replace

-- Window Management
vim.opt.splitbelow = true -- Horizontal splits open below
vim.opt.splitright = true -- Vertical splits open to the right
vim.opt.scrolloff = 999   -- Keep the cursor centered on the screen
vim.wo.wrap = false       -- Disable line wrapping

-- File Management
vim.opt.undofile = true  -- Save undo history to file
vim.opt.updatetime = 250 -- Faster update time for plugins and events

-- System Integration
vim.opt.mouse = 'a'      -- Enable mouse in all modes
vim.opt.timeoutlen = 300 -- Timeout for mapped sequences
vim.opt.ttimeoutlen = 30 -- Timeout for key codes

-- Disable unused remote-plugin providers (does not affect LSP, formatters, or DAP)
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Visual Helpers
vim.opt.list = true   -- Show hidden characters
vim.opt.listchars = { -- Define how hidden characters are displayed
    tab = '» ',
    trail = '·',
    nbsp = '␣',
    extends = '›',
    precedes = '‹',
}

-- Enable folding
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

-- Start with all folds open
vim.opt.foldlevel = 99

-- Only fold more than 2 lines
vim.opt.foldminlines = 2

-- Prevent folded lines from having their background overwritten
local function clear_folded_bg()
    local hl = vim.api.nvim_get_hl(0, { name = 'Folded', link = false })
    hl.bg, hl.ctermbg = nil, nil
    vim.api.nvim_set_hl(0, 'Folded', hl)
end

vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('folded-no-bg', { clear = true }),
    callback = clear_folded_bg,
})
clear_folded_bg()

-- Filetype Associations
vim.filetype.add {
    extension = {
        tf = 'terraform',
        tfvars = 'terraform',
        tfstate = 'json',
        hcl = 'hcl',
        cypher = 'cypher',
        yaml = 'yaml',
        yml = 'yaml',
        conf = 'dosini',
    },
    filename = {
        ['terraform.tfstate'] = 'json',
        ['.terraform.lock.hcl'] = 'hcl',
    },
    pattern = {
        ['*.ya?ml'] = 'yaml',
    },
}

-- Autocommands
-- Highlight text on yank
local yankHighlight = vim.api.nvim_create_augroup('highlight-yank', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
    group = yankHighlight,
    desc = 'Highlight when yanking text',
    callback = function()
        local hl = vim.hl or vim.highlight
        local highlight_op = hl.hl_op or hl.on_yank -- hl_op replaces on_yank in 0.13
        highlight_op()
    end,
})

-- Terraform-specific settings
local terraformGroup = vim.api.nvim_create_augroup('terraform-settings', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
    group = terraformGroup,
    pattern = 'terraform',
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.shiftwidth = 2
    end,
})

-- Clean up white space
vim.api.nvim_create_autocmd({ 'BufWritePre' }, {
    pattern = { '*' },
    callback = function(args)
        if not vim.bo[args.buf].modifiable then
            return
        end
        -- Trailing spaces are meaningful in these
        local keep_whitespace = { markdown = true, diff = true, gitcommit = true }
        if keep_whitespace[vim.bo[args.buf].filetype] then
            return
        end
        local view = vim.fn.winsaveview()
        vim.cmd [[%s/\s\+$//e]]
        vim.cmd [[%s/\n\+\%$//e]] -- Remove blank lines at end of file
        vim.fn.winrestview(view)
    end,
})

-- Cross-platform file/URL opening
vim.ui.open = function(path)
    if vim.fn.has('mac') == 1 then
        vim.fn.jobstart({ 'open', path }, { detach = true })
    else
        -- Linux/WSL: use xdg-open
        vim.fn.jobstart({ 'xdg-open', path }, { detach = true })
    end
end

-- Rounded border on diagnostic floats (matches noice hover border)
vim.diagnostic.config { float = { border = 'rounded' } }
