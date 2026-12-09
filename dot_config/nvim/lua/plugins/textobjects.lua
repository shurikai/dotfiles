require("nvim-treesitter-textobjects").setup({
    select = {
        lookahead = true,
        selection_modes = {
            ["@parameter.outer"] = "v",
            ["@function.outer"] = "V",
            ["@class.outer"] = "V",
        },
        include_surrounding_whitespace = true,
    },
    move = {
        set_jumps = true,
    },
})

local map = vim.keymap.set
local select = require("nvim-treesitter-textobjects.select")
local move = require("nvim-treesitter-textobjects.move")
local swap = require("nvim-treesitter-textobjects.swap")

-- Selection
for lhs, query in pairs({
    af = "@function.outer",
    ["if"] = "@function.inner",
    ac = "@class.outer",
    ic = "@class.inner",
}) do
    map({ "x", "o" }, lhs, function()
        select.select_textobject(query, "textobjects")
    end, {
        desc = "Select " .. query,
    })
end

-- Semantic scope
map({ "x", "o" }, "as", function()
    select.select_textobject("@local.scope", "locals")
end, { desc = "Select scope" })

-- Parameter swapping
map("n", "<leader>a", function()
    swap.swap_next("@parameter.inner")
end, { desc = "Swap next parameter" })

map("n", "<leader>A", function()
    swap.swap_previous("@parameter.inner")
end, { desc = "Swap previous parameter" })

-- Structural navigation
for lhs, args in pairs({
    ["]m"] = { "goto_next_start", "@function.outer" },
    ["[m"] = { "goto_previous_start", "@function.outer" },
    ["]M"] = { "goto_next_end", "@function.outer" },
    ["[M"] = { "goto_previous_end", "@function.outer" },

    ["]]"] = { "goto_next_start", "@class.outer" },
    ["[["] = { "goto_previous_start", "@class.outer" },
    ["]["] = { "goto_next_end", "@class.outer" },
    ["[]"] = { "goto_previous_end", "@class.outer" },

    ["]o"] = { "goto_next_start", "@loop.outer" },
    ["[o"] = { "goto_previous_start", "@loop.outer" },
}) do
    local fn = args[1]
    local query = args[2]
    local group = args[3] or "textobjects"

    map({ "n", "x", "o" }, lhs, function()
        move[fn](query, group)
    end, {
        desc = fn:gsub("_", " ") .. " " .. query,
    })
end
