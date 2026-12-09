local map = vim.keymap.set

-- Leader
map({ "n", "x" }, "<Space>", "<Nop>")

-- Clear search highlighting
map("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window below" })
map("n", "<C-k>", "<C-w>k", { desc = "Window above" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Window resizing
map("n", "<M-h>", "<cmd>vertical resize -2<CR>", {
    desc = "Decrease window width",
})
map("n", "<M-l>", "<cmd>vertical resize +2<CR>", {
    desc = "Increase window width",
})
map("n", "<M-j>", "<cmd>resize +2<CR>", {
    desc = "Increase window height",
})
map("n", "<M-k>", "<cmd>resize -2<CR>", {
    desc = "Decrease window height",
})

-- Buffers
map("n", "<S-q>", "<cmd>bdelete<CR>", {
    desc = "Close buffer",
})

-- Buffer management
map("n", "<leader>bd", "<cmd>bdelete<CR>", {
    desc = "Close buffer",
})

map("n", "<leader>bn", "<cmd>enew<CR>", {
    desc = "New buffer",
})

map("n", "<leader>bo", function()
    local current = vim.api.nvim_get_current_buf()

    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if
            buf ~= current
            and vim.bo[buf].buflisted
            and not vim.bo[buf].modified
            and vim.bo[buf].buftype == ""
        then
            local ok, err = pcall(vim.api.nvim_buf_delete, buf, { force = false })

            if not ok then
                vim.notify(tostring(err), vim.log.levels.WARN)
            end
        end
    end
end, {
    desc = "Close other unmodified file buffers",
})

-- Visual editing
map("x", "p", "P", { desc = "Paste without replacing register" })
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

-- Terminal
map("t", "<Esc><Esc>", "<C-\\><C-n>", {
    desc = "Exit terminal mode",
})

-- Workspace management
map("n", "<leader>pr", function()
    if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
        return
    end

    local root = vim.fs.root(0, {
        ".git",
        ".obsidian",
    })

    if root then
        vim.cmd.cd(vim.fn.fnameescape(root))
        vim.notify("Workspace: " .. root)
    else
        vim.notify("No workspace root found", vim.log.levels.INFO)
    end
end, {
    desc = "Set workspace to project root",
})

map("n", "<leader>pd", function()
    if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
        return
    end

    local dir = vim.fn.expand("%:p:h")

    vim.cmd.cd(vim.fn.fnameescape(dir))
    vim.notify("Workspace: " .. dir)
end, {
    desc = "Set workspace to file directory",
})

map("n", "<leader>pp", function()
    vim.notify(vim.fn.getcwd())
end, {
    desc = "Show workspace directory",
})

-- System clipboard
map({ "n", "x" }, "<leader>y", '"+y', {
    desc = "Yank to system clipboard",
})

map("n", "<leader>Y", '"+yy', {
    desc = "Yank line to system clipboard",
})
