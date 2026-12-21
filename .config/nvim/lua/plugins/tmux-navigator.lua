return {
    "christoomey/vim-tmux-navigator",
    cond = function()
        return not vim.env.REX_BLOCK or vim.env.REX_BLOCK == ''
    end,
    cmd = {
        "TmuxNavigateLeft",
        "TmuxNavigateDown",
        "TmuxNavigateUp",
        "TmuxNavigateRight",
        "TmuxNavigatePrevious",
        "TmuxNavigatorProcessList",
    },
    keys = {
        { "<c-h>",  "<cmd>TmuxNavigateLeft<cr>" },
        { "<c-j>",  "<cmd>TmuxNavigateDown<cr>" },
        { "<c-k>",  "<cmd>TmuxNavigateUp<cr>" },
        { "<c-l>",  "<cmd>TmuxNavigateRight<cr>" },
        { "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>" },
    },
}
