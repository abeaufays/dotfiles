if not vim.env.REX_BLOCK or vim.env.REX_BLOCK == '' then
    return
end

local function navigate(key, direction)
    return function()
        local previous = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        if vim.api.nvim_get_current_win() == previous then
            vim.system({ 'rex', 'focus', direction }, { text = true }, function(result)
                if result.code ~= 0 then
                    vim.schedule(function()
                        vim.notify('Rex navigation failed: ' .. vim.trim(result.stderr), vim.log.levels.ERROR)
                    end)
                end
            end)
        end
    end
end

for key, direction in pairs({ h = 'left', j = 'down', k = 'up', l = 'right' }) do
    vim.keymap.set('n', '<C-' .. key .. '>', navigate(key, direction), { desc = 'Navigate ' .. direction })
end
