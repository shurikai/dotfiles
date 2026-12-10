local opt = vim.opt_local

-- Prose editing
opt.wrap = true
opt.linebreak = true
opt.breakindent = true
opt.conceallevel = 2

-- Spell checking
opt.spell = true
opt.spelllang = "en_us"

-- Navigate display lines when text wraps
vim.keymap.set("n", "j", "gj", {
    buffer = true,
    desc = "Next display line",
})

vim.keymap.set("n", "k", "gk", {
    buffer = true,
    desc = "Previous display line",
})

local map = vim.keymap.set

if require("config.profile") == "development" then
    local select = require("nvim-treesitter-textobjects.select")
    local move = require("nvim-treesitter-textobjects.move")

    -- Markdown text objects
    for lhs, query in pairs({
        aS = "@section.outer",
        ah = "@heading.outer",
        af = "@codeblock.outer",
        ["if"] = "@codeblock.inner",
        al = "@listitem.outer",
    }) do
        map({ "x", "o" }, lhs, function()
            select.select_textobject(query, "textobjects")
        end, {
            buffer = true,
            desc = "Markdown " .. query,
        })
    end

    -- Markdown navigation
    for lhs, args in pairs({
        ["]h"] = { "goto_next_start", "@heading.outer" },
        ["[h"] = { "goto_previous_start", "@heading.outer" },
        ["]m"] = { "goto_next_start", "@codeblock.outer" },
        ["[m"] = { "goto_previous_start", "@codeblock.outer" },
        ["]l"] = { "goto_next_start", "@listitem.outer" },
        ["[l"] = { "goto_previous_start", "@listitem.outer" },
    }) do
        map({ "n", "x", "o" }, lhs, function()
            move[args[1]](args[2], "textobjects")
        end, {
            buffer = true,
            desc = "Markdown " .. args[2],
        })
    end
end

map("n", "<leader>ts", function()
    vim.wo.spell = not vim.wo.spell
end, {
    buffer = true,
    desc = "Toggle spelling",
})

map("n", "<leader>tc", function()
    vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0
end, {
    buffer = true,
    desc = "Toggle concealment",
})
