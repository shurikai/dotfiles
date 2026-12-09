local group = vim.api.nvim_create_augroup("treesitter", {
    clear = true,
})

vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(ev)
        if not pcall(vim.treesitter.start, ev.buf) then
            return
        end

        -- Treesitter indentation
        vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

        -- Native Treesitter folding
        vim.wo.foldmethod = "expr"
        vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo.foldtext = ""
    end,
})
