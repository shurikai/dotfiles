local map = vim.keymap.set

-- Diagnostics
vim.diagnostic.config({
    severity_sort = true,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "E",
            [vim.diagnostic.severity.WARN] = "W",
            [vim.diagnostic.severity.INFO] = "I",
            [vim.diagnostic.severity.HINT] = "H",
        },
    },
    virtual_text = true,
})

-- Buffer-specific LSP configuration
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-attach", {
        clear = true,
    }),
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        if not client then
            return
        end

        -- Native completion
        if client:supports_method("textDocument/completion", ev.buf) then
            vim.lsp.completion.enable(true, client.id, ev.buf, {
                autotrigger = true,
            })
        end

        -- Prefer BasedPyright for Python hover documentation
        if client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
        end

        -- Buffer-specific mappings
        map("n", "gd", vim.lsp.buf.definition, {
            buffer = ev.buf,
            desc = "Go to definition",
        })

        map("n", "gD", vim.lsp.buf.declaration, {
            buffer = ev.buf,
            desc = "Go to declaration",
        })
    end,
})

-- Enable available language servers
local servers = {
    -- LUA
    lua_ls = "lua-language-server",
    -- Python
    basedpyright = "basedpyright-langserver",
    ruff = "ruff",
    -- Markdown
    markdown_oxide = "markdown-oxide",
    -- Go
    gopls = "gopls",
    -- Java
    jdtls = "jdtls",
    -- JavaScript / Typescript
    ts_ls = "typescript-language-server",
    biome = "biome",
    -- YAML
    yamlls = "yaml-language-server",
}

for server, executable in pairs(servers) do
    if vim.fn.executable(executable) == 1 then
        vim.lsp.enable(server)
    end
end
