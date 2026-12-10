local api = vim.api

local development = require("config.profile") == "development"

-- Syntax nodes that represent named scopes.
local scope_types = {
    function_definition = true,
    function_declaration = true,
    local_function = true,
    method_definition = true,
    method_declaration = true,
    class_definition = true,
    class_declaration = true,
    struct_specifier = true,
    interface_declaration = true,
    type_spec = true,
    arrow_function = true,
    function_expression = true,
    constructor_declaration = true,
    record_declaration = true,
    enum_declaration = true,
}

-- Escape literal percent signs in statusline expressions.
local function escape(text)
    return (text:gsub("%%", "%%%%"))
end

-- Derive colors from the active colorscheme.
local function highlights()
    local function hl(name)
        return api.nvim_get_hl(0, {
            name = name,
            link = false,
        })
    end

    local active = hl("WinBar")
    local inactive = hl("WinBarNC")

    local function foreground(name, source)
        api.nvim_set_hl(0, "WinBar" .. name, {
            fg = hl(source).fg,
            bg = active.bg,
        })
    end

    foreground("Context", "Function")
    foreground("Muted", "Comment")
    foreground("Error", "DiagnosticError")
    foreground("Warn", "DiagnosticWarn")
    foreground("Info", "DiagnosticInfo")
    foreground("Hint", "DiagnosticHint")

    api.nvim_set_hl(0, "WinBarInactive", {
        fg = hl("Comment").fg,
        bg = inactive.bg,
    })
end

-- Find named enclosing Treesitter scopes.
local function get_context(win)
    local buf = api.nvim_win_get_buf(win)

    if not development then
        local name = api.nvim_buf_get_name(buf)

        return name == "" and "[No Name]"
            or vim.fn.fnamemodify(name, ":~:.")
    end

    local cursor = api.nvim_win_get_cursor(win)

    local ok, node = pcall(vim.treesitter.get_node, {
        bufnr = buf,
        pos = { cursor[1] - 1, cursor[2] },
        ignore_injections = true,
    })

    if not ok or not node then
        return ""
    end

    local scopes = {}

    while node do
        local kind = node:type()
        local name

        if scope_types[kind] then
            name = node:field("name")[1]
        elseif kind == "section" then
            for child in node:iter_children() do
                if child:type() == "atx_heading" or child:type() == "setext_heading" then
                    name = child:field("heading_content")[1]
                    break
                end
            end
        end

        if name then
            local text = vim.treesitter.get_node_text(name, buf)
            text = vim.trim((text:gsub("%s+", " ")))

            if text ~= "" then
                table.insert(scopes, 1, text)
            end
        end

        node = node:parent()
    end

    return table.concat(scopes, " › ")
end

-- Update window-local breadcrumb state.
local function update_context()
    local win = api.nvim_get_current_win()

    if vim.bo.buftype ~= "" then
        vim.w[win].winbar_context = ""
        return
    end

    vim.w[win].winbar_context = get_context(win)
end

-- Buffer diagnostic counts
local function diagnostic_component(buf)
    local counts = vim.diagnostic.count(buf)
    local severity = vim.diagnostic.severity
    local parts = {}

    for _, item in ipairs({
        { severity.ERROR, "WinBarError", "E:" },
        { severity.WARN, "WinBarWarn", "W:" },
        { severity.INFO, "WinBarInfo", "I:" },
        { severity.HINT, "WinBarHint", "H:" },
    }) do
        local count = counts[item[1]] or 0

        if count > 0 then
            parts[#parts + 1] = "%#" .. item[2] .. "#" .. item[3] .. count
        end
    end

    return table.concat(parts, " ")
end

local function lsp_component(buf)
    local names = {}

    for _, client in
        ipairs(vim.lsp.get_clients({
            bufnr = buf,
        }))
    do
        names[#names + 1] = client.name
    end

    table.sort(names)

    if #names == 0 then
        return ""
    end

    return "%#WinBarMuted#" .. escape(table.concat(names, " · "))
end

-- Render the winbar for its associated window.
local function render()
    local win = tonumber(vim.g.statusline_winid) or api.nvim_get_current_win()

    local buf = api.nvim_win_get_buf(win)
    local active = win == api.nvim_get_current_win()
    local context = vim.w[win].winbar_context or ""

    if not active then
        return "%#WinBarInactive# " .. "%<" .. escape(context) .. "%=" .. "%*"
    end

    local right = table.concat(
        vim.tbl_filter(function(part)
            return part ~= ""
        end, {
            diagnostic_component(buf),
            lsp_component(buf),
        }),
        "  "
    )

    return "%#WinBarContext# "
        .. "%<"
        .. escape(context)
        .. "%="
        .. right
        .. "%#WinBarMuted# "
        .. "%*"
end

-- Expose the renderer to Neovim's statusline evaluator.
_G.CastaneaWinbar = render

local expression = "%!v:lua.CastaneaWinbar()"

local function configure_window()
    local win = api.nvim_get_current_win()

    if
        api.nvim_win_get_config(win).relative ~= ""
        or vim.bo.buftype ~= ""
        or vim.bo.filetype == "oil"
    then
        vim.wo[win].winbar = ""
        return
    end

    vim.wo[win].winbar = expression
    update_context()
end

-- Lifecycle
local group = api.nvim_create_augroup("custom-winbar", {
    clear = true,
})

api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = highlights,
})

api.nvim_create_autocmd({
    "BufWinEnter",
    "WinEnter",
    "FileType",
}, {
    group = group,
    callback = configure_window,
})

api.nvim_create_autocmd({
    "CursorMoved",
    "CursorMovedI",
    "TextChanged",
    "TextChangedI",
}, {
    group = group,
    callback = update_context,
})

api.nvim_create_autocmd({
    "DiagnosticChanged",
    "LspAttach",
    "LspDetach",
}, {
    group = group,
    callback = function()
        vim.schedule(function()
            vim.cmd("redrawstatus")
        end)
    end,
})

highlights()
configure_window()
