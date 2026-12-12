-- was imports/autostart.conf. exec-once -> the hyprland.start event (runs once, not on reload).
-- `[workspace 1 silent] cmd` -> hl.exec_cmd(cmd, { workspace = "1 silent" }).
-- exec_cmd runs `sh -c cmd`, so pipes/&&/$(...) keep working.

hl.on("hyprland.start", function()
    -- D8 (owner: replace wl-clipboard-history with cliphist; kept for script compatibility only, no bind).
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
--    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("dunst")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")

    -- antimicrox re-enabled 2026-10-25 (Option C step 2). --eventgen uinput: don't let XDG_SESSION_TYPE pick XTest (I37).
    -- 2026-12-11: now started by antimicrox.service (systemctl --user, same args) so the controller daemon's
    -- desync auto-restart reaches the running instance. Don't re-enable here or every press fires twice.
    -- hl.exec_cmd("antimicrox --hidden --eventgen uinput --profile ~/.config/antimicrox/generic.gamecontroller.amgp")

    -- this is kind of brittle and might also not be needed since TVs generally only have 1 monitor
    hl.exec_cmd("xrandr --output $(hyprctl monitors -j | jq -r '.[0] | .name') --primary")

    -- ssh. D7 (owner: rely on systemd's ssh-agent.socket): the autostart `ssh-agent -a` line was dropped;
    -- the socket is exported by D3 in env.lua. D9 (owner: AddKeysToAgent yes in ~/.ssh/config): the autostart
    -- `ssh-add` line was dropped; keys are added to the agent on first use.

    -- 2026-11-30 (NTSU): the hub is the only GUI started at login; every other app (Steam, Lutris, RPCS3,
    -- Jellyfin, YouTube) is opened from the hub or the launcher.
    hl.exec_cmd("hyprtv-hub", { workspace = "1" })
end)
