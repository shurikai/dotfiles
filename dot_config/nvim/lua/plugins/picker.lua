local fzf = require("fzf-lua")
local map = vim.keymap.set

fzf.setup({
    file_icons = false,
    git_icons = false,
})

fzf.register_ui_select()

-- Primary pickers
map("n", "<leader><space>", fzf.files, { desc = "Find files" })
map("n", "<leader>,", fzf.buffers, { desc = "Buffers" })
map("n", "<leader>/", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>:", fzf.command_history, {
    desc = "Command history",
})

-- Find
map("n", "<leader>fc", function()
    fzf.files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Find config files" })

map("n", "<leader>ff", fzf.files, { desc = "Find files" })
map("n", "<leader>fg", fzf.git_files, { desc = "Git files" })
map("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
-- Find files relative to the current file
map("n", "<leader>fd", function()
    fzf.files({
        cwd = vim.fn.expand("%:p:h"),
    })
end, {
    desc = "Find files in current directory",
})

-- Search content
map("n", "<leader>sb", fzf.blines, { desc = "Search buffer" })
map("n", "<leader>sB", fzf.lines, { desc = "Search buffers" })
map("n", "<leader>sg", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>sw", fzf.grep_cword, { desc = "Search word" })
map("x", "<leader>sw", fzf.grep_visual, {
    desc = "Search selection",
})

-- Search editor resources
map("n", '<leader>s"', fzf.registers, { desc = "Registers" })
map("n", "<leader>s/", fzf.search_history, { desc = "Search history" })
map("n", "<leader>sa", fzf.autocmds, { desc = "Autocommands" })
map("n", "<leader>sc", fzf.command_history, { desc = "Command history" })
map("n", "<leader>sC", fzf.commands, { desc = "Commands" })
map("n", "<leader>sh", fzf.helptags, { desc = "Help pages" })
map("n", "<leader>sH", fzf.highlights, { desc = "Highlights" })
map("n", "<leader>sj", fzf.jumps, { desc = "Jumplist" })
map("n", "<leader>sk", fzf.keymaps, { desc = "Keymaps" })
map("n", "<leader>sl", fzf.loclist, { desc = "Location list" })
map("n", "<leader>sm", fzf.marks, { desc = "Marks" })
map("n", "<leader>sM", fzf.manpages, { desc = "Man pages" })
map("n", "<leader>sq", fzf.quickfix, { desc = "Quickfix list" })
map("n", "<leader>sR", fzf.resume, { desc = "Resume picker" })
-- Search content relative to the current file
map("n", "<leader>sG", function()
    fzf.live_grep({
        cwd = vim.fn.expand("%:p:h"),
    })
end, {
    desc = "Grep current file directory",
})

-- Git
map("n", "<leader>gb", fzf.git_branches, { desc = "Git branches" })
map("n", "<leader>gl", fzf.git_commits, { desc = "Git log" })
map("n", "<leader>gs", fzf.git_status, { desc = "Git status" })
map("n", "<leader>gS", fzf.git_stash, { desc = "Git stash" })
map("n", "<leader>gf", fzf.git_bcommits, { desc = "Git file history" })
map("n", "<leader>gd", fzf.git_hunks, {
    desc = "Git diff hunks",
})

map("n", "<leader>gD", fzf.git_diff, {
    desc = "Git diff files",
})

map("n", "<leader>gL", fzf.git_blame, {
    desc = "Git blame",
})

map("n", "<leader>gw", fzf.git_worktrees, {
    desc = "Git worktrees",
})

-- Appearance
map("n", "<leader>uC", fzf.colorschemes, { desc = "Color schemes" })

-- Diagnostics
map("n", "<leader>sd", fzf.diagnostics_workspace, {
    desc = "Workspace diagnostics",
})

map("n", "<leader>sD", fzf.diagnostics_document, {
    desc = "Document diagnostics",
})

if require("config.profile") == "development" then
    -- LSP symbols
    map("n", "<leader>ss", fzf.lsp_document_symbols, {
        desc = "Document symbols",
    })

    map("n", "<leader>sS", fzf.lsp_live_workspace_symbols, {
        desc = "Workspace symbols",
    })
end
