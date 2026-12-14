-- hyprland.start runs once at startup, not on reload.
-- exec_cmd runs `sh -c cmd`, so pipes/&&/$(...) work.

-- the wallpaper desktop step at login, see hyprpaper below
local WALLPAPER_DESKTOP_CMD = table.concat({
    "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE",
    "systemctl --user cat hyprtv-wallpaper-desktop.service >/dev/null 2>&1 || exit 0",
    'sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.hyprpaper.sock"',
    "i=0",
    'while [ ! -S "$sock" ] && [ "$i" -lt 100 ]; do sleep 0.1; i=$((i + 1)); done',
    '[ -S "$sock" ] || { echo "hyprpaper is not running; wallpaper desktop step skipped" >&2; exit 0; }',
    "systemctl --user start --no-block hyprtv-wallpaper-desktop.service",
}, "; ")

hl.on("hyprland.start", function()
    -- clipboard history, for script compatibility only (no bind)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    -- user units get the session's environment. HYPRLAND_INSTANCE_SIGNATURE is for hyprctl in user services
    -- (hyprtv-theme's wallpaper desktop step). Hyprland imports these itself at startup too; listing them here
    -- keeps that from being the only source
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    -- polkit agent: hyprpolkitagent runs as a systemd user service (enabled by enable_daemon_service.sh);
    -- the KDE agent is the fallback, start only one of them
--    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("dunst")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hyprpaper")
    -- hyprpaper starts on the static default.png from hyprpaper.conf. Once its IPC socket is up (at most 10 s), run
    -- hyprtv-theme's desktop step once so the desktop shows the picture the wallpaper state file names; after that
    -- hyprtv-wallpaper-desktop.path follows every change. exec_cmd commands run side by side, so this one imports the
    -- environment itself before it starts the unit. Skipped when hyprtv-theme (or a version with the unit) isn't installed
    hl.exec_cmd(WALLPAPER_DESKTOP_CMD)
    hl.exec_cmd("hypridle")

    -- antimicrox runs as antimicrox.service (shipped by hyprtv-controller-daemon, enabled by enable_daemon_service.sh)

    -- this is kind of brittle and might also not be needed since TVs generally only have 1 monitor
    hl.exec_cmd("xrandr --output $(hyprctl monitors -j | jq -r '.[0] | .name') --primary")

    -- 2026-11-30 (NTSU): the hub is the only GUI started at login; every other app (Steam, Lutris, RPCS3,
    -- Jellyfin, YouTube) is opened from the hub or the launcher.
    hl.exec_cmd("hyprtv-hub", { workspace = "1" })
end)
