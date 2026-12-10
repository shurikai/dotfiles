
local development = require("config.profile") == "development"

local packages = {
    "https://github.com/sainnhe/everforest",
    "https://github.com/ibhagwan/fzf-lua",
    "https://github.com/stevearc/oil.nvim",
    "https://github.com/nvim-mini/mini.ai",
    "https://github.com/nvim-mini/mini.surround",
    "https://github.com/nvim-mini/mini.align",
    "https://github.com/lewis6991/gitsigns.nvim",
}

if development then
    vim.list_extend(packages, {
        "https://github.com/stevearc/conform.nvim",
        "https://github.com/neovim/nvim-lspconfig",
        {
            src = "https://github.com/nvim-treesitter/nvim-treesitter",
            version = "main",
        },
        {
            src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
            version = "main",
        },
        "https://github.com/mfussenegger/nvim-lint",
    })
end

vim.pack.add(packages)
