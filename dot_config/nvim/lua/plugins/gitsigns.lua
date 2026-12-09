local gs = require("gitsigns")

gs.setup({
    on_attach = function(bufnr)
        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, {
                buffer = bufnr,
                desc = desc,
            })
        end

        -- Navigation
        map("n", "]c", function()
            if vim.wo.diff then
                vim.cmd.normal({ "]c", bang = true })
            else
                gs.nav_hunk("next")
            end
        end, "Next hunk")

        map("n", "[c", function()
            if vim.wo.diff then
                vim.cmd.normal({ "[c", bang = true })
            else
                gs.nav_hunk("prev")
            end
        end, "Previous hunk")

        -- Hunk operations
        map("n", "<leader>hs", gs.stage_hunk, "Stage/unstage hunk")
        map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")

        map("x", "<leader>hs", function()
            gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Stage/unstage selection")

        map("x", "<leader>hr", function()
            gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "Reset selection")

        -- Buffer operations
        map("n", "<leader>hS", gs.stage_buffer, "Stage buffer")
        map("n", "<leader>hR", gs.reset_buffer, "Reset buffer")

        -- Inspection
        map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
        map("n", "<leader>hi", gs.preview_hunk_inline, "Preview hunk inline")

        map("n", "<leader>hb", function()
            gs.blame_line({ full = true })
        end, "Blame line")

        -- Diff
        map("n", "<leader>hd", gs.diffthis, "Diff buffer")

        map("n", "<leader>hD", function()
            gs.diffthis("~")
        end, "Diff against previous commit")

        -- Quickfix
        map("n", "<leader>hq", gs.setqflist, "Buffer hunks")

        map("n", "<leader>hQ", function()
            gs.setqflist("all")
        end, "Repository hunks")

        -- Toggles
        map("n", "<leader>tb", gs.toggle_current_line_blame, "Toggle blame")
        map("n", "<leader>td", gs.toggle_deleted, "Toggle deleted lines")
        map("n", "<leader>tw", gs.toggle_word_diff, "Toggle word diff")

        -- Text objects
        map({ "o", "x" }, "ih", gs.select_hunk, "Git hunk")
    end,
})
