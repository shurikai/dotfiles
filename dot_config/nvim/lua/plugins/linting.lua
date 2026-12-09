local lint = require("lint")

local linters = {
    sh = "shellcheck",
    bash = "shellcheck",
    dockerfile = "hadolint",
}

local function lint_buffer()
    local buf = vim.api.nvim_get_current_buf()

    if vim.bo[buf].buftype ~= "" then
        return
    end

    local ft = vim.bo[buf].filetype
    local name = vim.api.nvim_buf_get_name(buf)

    local linter = linters[ft]

    -- Markdown documentation, but not Obsidian notes.
    if ft == "markdown" then
        if vim.fs.root(buf, { ".obsidian" }) then
            return
        end

        if
            vim.fs.root(buf, {
                ".markdownlint.json",
                ".markdownlint.jsonc",
                ".markdownlint.yaml",
                ".markdownlint.yml",
                ".markdownlint-cli2.jsonc",
                ".markdownlint-cli2.yaml",
                ".markdownlint-cli2.cjs",
                ".markdownlint-cli2.mjs",
            })
        then
            linter = "markdownlint-cli2"
        end
    end

    -- GitHub Actions workflows.
    if ft == "yaml" or ft == "yaml.ghaction" then
        if name:match("/%.github/workflows/") then
            linter = "actionlint"
        end
    end

    if linter and vim.fn.executable(linter) == 1 then
        lint.try_lint(linter)
    end
end

vim.api.nvim_create_autocmd({
    "BufWinEnter",
    "BufWritePost",
}, {
    group = vim.api.nvim_create_augroup("linting", {
        clear = true,
    }),
    callback = lint_buffer,
})

vim.keymap.set("n", "<leader>ll", lint_buffer, {
    desc = "Lint buffer",
})
