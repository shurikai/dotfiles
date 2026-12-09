local api = vim.api

local modes = {
    n = "Normal",
    no = "Normal",
    i = "Insert",
    v = "Visual",
    V = "Visual",
    ["\22"] = "Visual",
    s = "Visual",
    S = "Visual",
    ["\19"] = "Visual",
    R = "Replace",
    c = "Command",
    t = "Insert",
}

local remote_host = (vim.env.SSH_CONNECTION or vim.env.SSH_TTY) and vim.uv.os_gethostname() or nil

local function escape(text)
    return (text:gsub("%%", "%%%%"))
end

local function segment(group, text)
    return "%#" .. group .. "#" .. escape(text)
end

-- Derive colors from the active colorscheme.
local function highlights()
    local function hl(name)
        return api.nvim_get_hl(0, {
            name = name,
            link = false,
        })
    end

    local normal = hl("Normal")
    local statusline = hl("StatusLine")

    local backgrounds = {
        base = normal.bg or statusline.bg,
        document = 0x414b50,
        workspace = 0x343f44,
        git = 0x30383d,
        metadata = 0x343f44,
    }

    local function foreground(name, source, section, bold)
        api.nvim_set_hl(0, "Status" .. name, {
            fg = hl(source).fg or normal.fg,
            bg = backgrounds[section],
            bold = bold or false,
        })
    end

    local function mode(name, source)
        api.nvim_set_hl(0, "StatusMode" .. name, {
            fg = normal.bg,
            bg = hl(source).fg,
            bold = true,
        })
    end

    -- Mode colors
    mode("Normal", "Function")
    mode("Insert", "DiagnosticInfo")
    mode("Visual", "Type")
    mode("Replace", "DiagnosticError")
    mode("Command", "Identifier")

    -- Section backgrounds
    foreground("Base", "Normal", "base")
    foreground("Document", "Normal", "document")
    foreground("WorkspaceBase", "Normal", "workspace")
    foreground("GitBase", "Normal", "git")
    foreground("Metadata", "Normal", "metadata")

    -- Document
    foreground("Filename", "Normal", "document", true)
    foreground("Modified", "DiagnosticWarn", "document")
    foreground("Readonly", "Comment", "document")

    -- Workspace
    foreground("Workspace", "Identifier", "workspace")
    foreground("WorkspaceMuted", "Comment", "workspace")
    foreground("Host", "DiagnosticWarn", "workspace")

    -- Git
    foreground("Branch", "Normal", "git")
    foreground("GitMuted", "Comment", "git")
    foreground("Added", "DiagnosticOk", "git")
    foreground("Changed", "DiagnosticWarn", "git")
    foreground("Removed", "DiagnosticError", "git")

    -- Metadata
    foreground("Filetype", "Type", "metadata")
    foreground("Muted", "Comment", "metadata")

    -- Transient information
    foreground("Error", "DiagnosticError", "base")
end

-- Current editor mode
local function mode_highlight()
    local current = api.nvim_get_mode().mode

    return "StatusMode" .. (modes[current] or modes[current:sub(1, 1)] or "Normal")
end

-- Filename of current buffer
local function filename_component(buf)
    local name = api.nvim_buf_get_name(buf)

    local filename = name ~= "" and vim.fn.fnamemodify(name, ":t") or "[No Name]"

    local result = segment("StatusFilename", filename)

    if vim.bo[buf].modified then
        result = result .. segment("StatusModified", " +")
    end

    if vim.bo[buf].readonly then
        result = result .. segment("StatusReadonly", " RO")
    end

    return result
end

-- Hostname component
local function host_component()
    if not remote_host then
        return ""
    end

    return segment("StatusHost", "@" .. remote_host)
end

-- Git branch and buffer change counts
local function git_component(buf)
    local status = vim.b[buf].gitsigns_status_dict

    if not status or not status.head or status.head == "" then
        return ""
    end

    local parts = {
        segment("StatusGitMuted", "git:") .. segment("StatusBranch", status.head),
    }

    for _, item in ipairs({
        { "added", "StatusAdded", "+" },
        { "changed", "StatusChanged", "~" },
        { "removed", "StatusRemoved", "-" },
    }) do
        local count = status[item[1]] or 0

        if count > 0 then
            parts[#parts + 1] = segment(item[2], item[3] .. count)
        end
    end

    return table.concat(parts, " ")
end

-- Filetype
local function filetype_component(buf)
    local ft = vim.bo[buf].filetype

    if ft == "" then
        return ""
    end

    return segment("StatusFiletype", ft)
end

local function recording_component()
    local register = vim.fn.reg_recording()

    if register == "" then
        return ""
    end

    return segment("StatusError", "REC @" .. register)
end

-- Wordcount on the right end of the statusline
local function wordcount_component(buf)
    if vim.bo[buf].filetype ~= "markdown" then
        return ""
    end

    if buf ~= api.nvim_get_current_buf() then
        return ""
    end

    local count = vim.fn.wordcount()

    if count.visual_words then
        return segment("StatusMuted", count.visual_words .. " selected")
    end

    return segment("StatusMuted", count.words .. " words")
end

-- Workspace name/directory name on the left.
local function workspace_component(win)
    local cwd = vim.fn.getcwd(api.nvim_win_get_number(win), 0)

    local name = vim.fn.fnamemodify(cwd, ":t")

    if cwd == vim.env.HOME then
        name = "~"
    elseif name == "" then
        name = cwd
    end

    return segment("StatusWorkspaceMuted", "cwd:") .. segment("StatusWorkspace", name)
end

-- Join only nonempty components.
local function join(parts)
    return table.concat(
        vim.tbl_filter(function(part)
            return part ~= ""
        end, parts),
        "  "
    )
end

-- Section helper
local function section(group, content)
    if content == "" then
        return ""
    end

    local highlight = "%#" .. group .. "#"

    return highlight .. " " .. content .. highlight .. " " .. "%#StatusBase#"
end

-- Render the global statusline.
local function render()
    local win = tonumber(vim.g.statusline_winid) or api.nvim_get_current_win()

    local buf = api.nvim_win_get_buf(win)
    local mode_hl = mode_highlight()

    local document = section("StatusDocument", filename_component(buf))

    local workspace = section(
        "StatusWorkspaceBase",
        join({
            host_component(),
            workspace_component(win),
        })
    )

    local git = section("StatusGitBase", git_component(buf))

    local metadata = section(
        "StatusMetadata",
        join({
            wordcount_component(buf),
            filetype_component(buf),
        })
    )

    local recording = section("StatusBase", recording_component())

    return segment(mode_hl, "  ")
        .. "%#StatusBase#"
        .. document
        .. workspace
        .. git
        .. recording
        .. "%<%="
        .. metadata
        .. "%#"
        .. mode_hl
        .. "#"
        .. " %l:%c  %p%% %*"
end

_G.CastaneaStatusline = render

-- Refresh highlights when changing themes.
local group = api.nvim_create_augroup("custom-statusline", {
    clear = true,
})

api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = highlights,
})

-- Refresh workspace, mode, and recording indicators.
api.nvim_create_autocmd({
    "DirChanged",
    "ModeChanged",
    "RecordingEnter",
    "RecordingLeave",
}, {
    group = group,
    callback = function()
        vim.schedule(function()
            vim.cmd("redrawstatus")
        end)
    end,
})

api.nvim_create_autocmd("User", {
    group = group,
    pattern = "GitSignsUpdate",
    callback = function()
        vim.cmd("redrawstatus")
    end,
})

highlights()

vim.opt.statusline = "%!v:lua.CastaneaStatusline()"
