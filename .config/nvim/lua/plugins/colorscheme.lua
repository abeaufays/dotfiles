return {
    {
        'folke/tokyonight.nvim',
        lazy = false,
        priority = 1000,
        config = function(plugin)
            vim.opt.rtp:append(plugin.dir .. '/packages/neovim')
            require('tokyonight').setup {
                on_highlights = function(hl, _)
                    -- Between function blue (#82aaff) and type teal (#4fd6be)
                    hl['@lsp.type.namespace.python'] = { fg = '#7dcfe8' }
                    hl['pythonInclude'] = { fg = '#c099ff' } -- keyword purple, same as import keywords
                end,
            }
        end,
    },
}
