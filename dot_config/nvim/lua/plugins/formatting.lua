local conform = require("conform")

conform.setup({
    formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_format" },

        go = {
            "gofumpt",
            "gofmt",
            stop_after_first = true,
        },

        sh = { "shfmt" },
        bash = { "shfmt" },
        toml = { "taplo" },

        html = { "prettier" },
        css = { "prettier" },
        yaml = { "prettier" },

        -- Java uses LSP formatting for now.
        java = { lsp_format = "fallback" },
    },

    default_format_opts = {
        lsp_format = "never",
    },

    notify_on_error = true,
    notify_no_formatters = true,
})

vim.keymap.set({ "n", "x" }, "<leader>lf", function()
    conform.format({
        async = true,
    })
end, {
    desc = "Format buffer or selection",
})
