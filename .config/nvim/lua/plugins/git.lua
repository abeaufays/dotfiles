return {
    {
        'tpope/vim-fugitive',
        config = function()
            local repeatable_move = require 'nvim-treesitter-textobjects.repeatable_move'
            local repeatable_hunk_move = repeatable_move.make_repeatable_move(function(opts)
                if vim.wo.diff then
                    vim.cmd.normal { opts.forward and ']c' or '[c', bang = true }
                else
                    local mini_diff = require 'mini.diff'
                    if mini_diff.get_buf_data(0) then
                        mini_diff.goto_hunk(opts.forward and 'next' or 'prev')
                    end
                end
            end)

            vim.keymap.set('n', ']c', function()
                repeatable_hunk_move { forward = true }
            end, { desc = 'Next change' })

            vim.keymap.set('n', '[c', function()
                repeatable_hunk_move { forward = false }
            end, { desc = 'Previous change' })

            vim.keymap.set('n', '<leader>gB', function()
                local file = vim.fn.expand '%'
                local line = vim.fn.line '.'
                -- Get commit hash from git blame
                local blame = vim.fn.system(string.format('git blame -L %d,%d --porcelain %s', line, line, file))
                local commit = blame:match '^(%x+)'
                if commit and commit ~= '0000000000000000000000000000000000000000' then
                    -- Find and open PR using gh
                    vim.fn.system(string.format('gh pr view --web $(gh pr list --search "%s" --state merged --json number --jq ".[0].number")', commit))
                else
                    print 'No commit found for this line'
                end
            end, { desc = '[B]lame: open PR introducing line' })
            vim.keymap.set('n', '<leader>gd', '<cmd>Gdiffsplit<cr>', { desc = '[D]iff this file' })
            vim.keymap.set('n', '<leader>gs', function()
                local mini_diff = require 'mini.diff'
                return mini_diff.get_buf_data(0) and mini_diff.operator 'apply' .. 'gh' or ''
            end, { expr = true, remap = true, desc = '[S]tage hunk' })
            vim.keymap.set('n', '<leader>gr', function()
                local mini_diff = require 'mini.diff'
                return mini_diff.get_buf_data(0) and mini_diff.operator 'reset' .. 'gh' or ''
            end, { expr = true, remap = true, desc = '[R]eset hunk' })
            vim.keymap.set('n', '<leader>ga', '<cmd>Git add -e % <cr>', { desc = '[A]dd this file editable' })
            vim.keymap.set('n', '<leader>gg', ':G ', { desc = '[G]it command' })
            vim.keymap.set('n', '<leader>gl', '<cmd>G -p lll<cr>', { desc = '[G]it command' }) -- This depends on a git alias in git/config
        end,
    },
}
