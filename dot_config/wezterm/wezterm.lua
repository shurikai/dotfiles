
local wezterm = require("wezterm")
local config = wezterm.config_builder()
local act = wezterm.action

-- Appearance

config.automatically_reload_config = true

-- Color configuration
config.color_schemes = {
    ["Everforest Hard Dark"] = {
        foreground = "#d3c6aa",
        background = "#272e33",

        cursor_bg = "#d3c6aa",
        cursor_fg = "#272e33",
        cursor_border = "#d3c6aa",

        selection_fg = "#d3c6aa",
        selection_bg = "#4c3743",

        ansi = {
            "#414b50",
            "#e67e80",
            "#a7c080",
            "#dbbc7f",
            "#7fbbb3",
            "#d699b6",
            "#83c092",
            "#d3c6aa",
        },

        brights = {
            "#859289",
            "#e67e80",
            "#a7c080",
            "#dbbc7f",
            "#7fbbb3",
            "#d699b6",
            "#83c092",
            "#d3c6aa",
        },
    },
}

config.color_scheme = "Everforest Hard Dark"

config.font = wezterm.font("IosevkaTermSlab Nerd Font", {
    weight = "Regular",
})

config.font_size = 16
config.adjust_window_size_when_changing_font_size = false

config.window_decorations = "RESIZE"
config.window_close_confirmation = "AlwaysPrompt"
config.default_cursor_style = "BlinkingBar"

config.scrollback_lines = 20000

config.inactive_pane_hsb = {
    brightness = 0.5,
}

-- Keybindings

config.leader = {
    key = "b",
    mods = "CTRL",
    timeout_milliseconds = 1000,
}

config.keys = {
    -- Send Ctrl-B when pressing Ctrl-B twice.
    {
        key = "b",
        mods = "LEADER|CTRL",
        action = act.SendKey({ key = "b", mods = "CTRL" }),
    },

    { key = "phys:Space", mods = "LEADER", action = act.ActivateCommandPalette },

    -- Panes
    { key = "s", mods = "LEADER", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
    { key = "v", mods = "LEADER", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
    { key = "h", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
    { key = "j", mods = "LEADER", action = act.ActivatePaneDirection("Down") },
    { key = "k", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
    { key = "l", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
    { key = "z", mods = "LEADER", action = act.TogglePaneZoomState },
    { key = "q", mods = "LEADER", action = act.CloseCurrentPane({ confirm = true }) },
    {
        key = "r",
        mods = "LEADER",
        action = act.ActivateKeyTable({
            name = "resize_pane",
            one_shot = false,
        }),
    },

    -- Tabs
    { key = "t", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
    { key = "[", mods = "LEADER", action = act.ActivateTabRelative(-1) },
    { key = "]", mods = "LEADER", action = act.ActivateTabRelative(1) },
    { key = "n", mods = "LEADER", action = act.ShowTabNavigator },

    -- Workspaces
    {
        key = "w",
        mods = "LEADER",
        action = act.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES" }),
    },
}

config.key_tables = {
    resize_pane = {
        { key = "h", action = act.AdjustPaneSize({ "Left", 1 }) },
        { key = "j", action = act.AdjustPaneSize({ "Down", 1 }) },
        { key = "k", action = act.AdjustPaneSize({ "Up", 1 }) },
        { key = "l", action = act.AdjustPaneSize({ "Right", 1 }) },
        { key = "Escape", action = "PopKeyTable" },
        { key = "Enter", action = "PopKeyTable" },
    },
}

-- Status indicators

local function basename(path)
    return path:match("([^/\\]+)$") or path
end

wezterm.on("update-status", function(window, pane)
    local stat = window:active_workspace()

    if window:active_key_table() then
        stat = window:active_key_table()
    end

    if window:leader_is_active() then
        stat = "LEADER"
    end

    local cmd = pane:get_foreground_process_name()
    cmd = cmd and basename(cmd) or ""

    window:set_left_status(wezterm.format({
        { Foreground = { Color = "#A7C080" } },
        { Text = "  " .. wezterm.nerdfonts.oct_table .. "  " .. stat },
        { Text = " " },
    }))

    local time = wezterm.strftime("%l:%M%P")

    window:set_right_status(wezterm.format({
        { Foreground = { Color = "#D699B6" } },
        { Text = cmd .. " " .. wezterm.nerdfonts.cod_terminal .. " " },
        { Foreground = { Color = "#859289" } },
        { Text = " | " },
        { Foreground = { Color = "#7FBBB3" } },
        { Text = time .. " " .. wezterm.nerdfonts.md_clock },
        { Text = " " },
    }))
end)

-- SSH domains are automatically discovered from ~/.ssh/config.

return config

