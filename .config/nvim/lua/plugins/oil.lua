return {
    'stevearc/oil.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
    lazy = false,
    config = function()
        require('oil').setup {
            view_options = {
                is_hidden_file = function(name)
                    return name:sub(1, 1) == '.' or name == '__pycache__'
                end,
            },
            use_default_keymaps = false, -- To remove some default keybinds colliding with tmux-navigator
            keymaps = {
                ['g?'] = { 'actions.show_help', mode = 'n' },
                ['<CR>'] = 'actions.select',
                ['<C-s>'] = { 'actions.select', opts = { horizontal = true } },
                ['<C-S>'] = { 'actions.select', opts = { vertical = true } },
                ['<C-t>'] = { 'actions.select', opts = { tab = true } },
                ['<C-p>'] = {
                    'actions.preview',
                    opts = {
                        split = 'belowright',
                    },
                },
                ['<C-c>'] = { 'actions.close', mode = 'n' },
                ['<C-R>'] = 'actions.refresh', -- Capital R avoid overriding redo
                ['-'] = { 'actions.parent', mode = 'n' },
                ['_'] = { 'actions.open_cwd', mode = 'n' },
                ['`'] = { 'actions.cd', mode = 'n' },
                ['g~'] = { 'actions.cd', opts = { scope = 'tab' }, mode = 'n' },
                ['gs'] = { 'actions.change_sort', mode = 'n' },
                ['gx'] = 'actions.open_external',
                ['g.'] = { 'actions.toggle_hidden', mode = 'n' },
                ['g\\'] = { 'actions.toggle_trash', mode = 'n' },
            },
        }
        vim.keymap.set('n', '<leader>-', '<cmd>Oil<CR>', { desc = '[-] directory view' })
    end,
}
