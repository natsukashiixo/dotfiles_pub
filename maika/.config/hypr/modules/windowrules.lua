-- was imports/windowrules.conf. `float = on` -> true. Regex is RE2; `negative:` prefix negates.
local function float_class(name, class)
    hl.window_rule({ name = name, match = { class = class }, float = true })
end
local function float_title(name, title)
    hl.window_rule({ name = name, match = { title = title }, float = true })
end

float_class("File-Progress_Float", "file_progress")
float_class("Confirm-Dialog_Float", "confirm")
float_class("Dialog_Float", "dialog")
float_class("Download_Float", "download")

hl.window_rule({
    name  = "Notification_Float_Top_Right",
    match = { class = "^(notification)$" },
    float = true,
    size  = { 64, 256 },
    move  = { "monitor_w*0.9", "15" }, -- was ((monitor_w*0.9)) (15)
})

float_class("Error_Float", "error")
float_class("Splash_Float", "splash")
float_class("Confirm-Reset_Float", "confirmreset")
float_title("Open-File_Float", "Open File")
-- 2026-12-03 ERIKA: portal file pickers (Tauri/Electron apps). Tiled, the HTPC rule below made them
-- fullscreen, and GTK hides the header bar (Cancel/Select) of a fullscreen dialog. Pinned like the
-- polkit dialog, so misc.on_focus_under_fullscreen doesn't hand it the fullscreen either.
-- Apps that draw GTK's chooser in-process (Doska/Tauri: class deck-desktop) are matched by its titles.
for name, match in pairs({
    ["Portal-File-Chooser_Float"] = { class = "^(xdg-desktop-portal-gtk)$" },
    ["GTK-File-Chooser_Float"]    = { title = "^(Select Folder|Select Folders|Open File|Open Files|Save File)$" },
}) do
    hl.window_rule({
        name   = name,
        match  = match,
        float  = true,
        pin    = true,
        size   = { 1344, 810 },
        center = true,
    })
end
float_title("Branch-Dialog_Float", "branchdialog")
float_class("LXAppearance_Float", "Lxappearance")

float_class("File-Roller_Float", "file-roller")
float_title("Picture-in-Picture_Float", "^(Picture-in-Picture)$")

-- 2026-11-21: removed Steam_Chat_Float_Centered (floated every Steam window not titled exactly "Steam").
-- Steam's startup windows map with an empty/other title, so the main client floated above the
-- monocle stack without taking focus. Real transient dialogs still auto-float via X11 hints.

hl.window_rule({
    name  = "Steam_Friends-List_Float",
    match = { class = "steam", title = "Friends List" },
    float = true,
    size  = { 400, 600 },
    move  = { "monitor_w*0.84", "monitor_h*0.02" },
})

-- 2026-11-23: Wine/Proton games (class "something.exe", Steam's "steam_app_<id>") sometimes float
-- themselves (kinkoi.exe did), which drops them out of the monocle cycle and the fullscreen rule
-- below. Tile them. If a game breaks when tiled, add a narrower exception above this rule;
-- `refocus-game` (~/.local/bin) gets a floating one back.
hl.window_rule({
    name  = "Games_Tile",
    match = { class = "^(.*\\.exe|steam_app_[0-9]+)$" },
    tile  = true,
})

-- HTPC: every tiled window opens fullscreen (no gaps/waybar). Dialogs, popups and the floating
-- rules above are excluded because `float = false` only matches tiled windows.
hl.window_rule({
    name       = "HTPC_Fullscreen_Tiled",
    match      = { float = false },
    fullscreen = true,
})

-- A tiled window that lost fullscreen (the hub after mpv closes) fills the screen too: gaps are 0
-- (general.lua), and no rounded corners. Floating windows keep theirs.
hl.window_rule({
    name     = "HTPC_Square_Tiled",
    match    = { float = false },
    rounding = 0,
})

-- 2026-11-29: a border (theme colours) only around the polkit password dialog.
hl.window_rule({ name = "Polkit_Border", match = { class = "hyprpolkitagent" }, border_size = 2 })

-- 2026-11-29: the polkit password dialog over the fullscreen apps (the updater runs pkexec):
-- floating (so HTPC_Fullscreen_Tiled leaves it alone), pinned (drawn above the fullscreen
-- window, on every workspace), keeps focus so the OSK types into it, no slide-in.
-- In the top half of the screen (the OSK takes the bottom half): 80% wide, 430 px tall at y = 3% (ends ~462; the OSK top is y=476 in password mode).
-- size matches ~/.config/hyprpolkitagent/hyprpolkitagent.conf (1536x430 on 1080p).
hl.window_rule({
    name              = "Polkit_Dialog",
    match             = { class = "^(hyprpolkitagent)$" },
    float             = true,
    size              = { 1536, 430 },
    move              = { "monitor_w*0.1", "monitor_h*0.03" },
    pin               = true,
    stay_focused      = true,
    focus_on_activate = true,
    no_anim           = true,
})

-- The KDE agent (fallback, and for comparison). Class unconfirmed until hyprctl clients shows it;
-- no size, as its dialog has a fixed layout (bigger only with QT_SCALE_FACTOR).
hl.window_rule({
    name              = "Polkit_KDE_Dialog",
    match             = { class = "^(org\\.kde\\.polkit-kde-authentication-agent-1)$" },
    float             = true,
    center            = true,
    pin               = true,
    stay_focused      = true,
    focus_on_activate = true,
    no_anim           = true,
    border_size       = 2,
})
