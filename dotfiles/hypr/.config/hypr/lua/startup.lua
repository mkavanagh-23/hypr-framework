local mode = require("lua.mode")
hl.on("hyprland.start", function()
    hl.exec_cmd(mode == "light" and "hyprpaper -c ~/.config/hypr/hyprpaper-light.conf" or "hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("mako")
    hl.exec_cmd("~/.scripts/clipboard.sh watch")
    if mode == "light" then
        hl.exec_cmd([[sh -c 'sleep 1; exec ~/.scripts/theme-switch.sh refresh']])
    end
    hl.exec_cmd("qs -c desktopBar")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd([[sh -c 'sleep 1.5; exec ~/.scripts/lock.sh']])

    -- If Hyprland starts with the lid already closed,
    -- disable the Framework internal display.
    hl.exec_cmd([[
        sh -c 'sleep 3; grep -q closed /proc/acpi/button/lid/*/state && hyprctl eval '\''hl.monitor({ output = "eDP-1", disabled = true })'\'''
    ]])
end)

-- hyprpaper only remembers a theme switch for the monitors connected at the time
hl.on("monitor.added", function()
    hl.exec_cmd([[sh -c 'sleep 1; exec ~/.scripts/theme-switch.sh refresh']])
end)
