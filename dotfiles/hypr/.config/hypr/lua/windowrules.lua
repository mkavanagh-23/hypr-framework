-- Disable transpaency for apps
for _, class in ipairs({
    "kitty", "mpv", "discord", "virt-manager", "com.hypixel.HytaleLauncher", "HytaleClient",
     "sh.cider.cider", "ai.storyteller.photocraft"
}) do
    local rule = { match = { class = "^(" .. class:gsub("%.", "\\.") .. ")$" },
                   opacity = "1.0 override 1.0 override" }
    if class == "zen" then rule.focus_on_activate = false end
    hl.window_rule(rule)
end

-- Turn off Hyprland's opacity for GTK and Kvantum (Qt) apps, found by the libraries they have
-- loaded. Their themes draw a see-through background instead. Browsers and Electron apps that
-- load GTK3 draw their own background, so they are solid unless they have a transparency setting
local function is_themed(window)
    local maps = window.pid and window.pid > 0 and io.open("/proc/" .. window.pid .. "/maps")
    if not maps then return false end
    local libraries = maps:read("a") or ""
    maps:close()
    for _, library in ipairs({ "libgtk-3", "libgtk-4", "libkvantum" }) do
        if libraries:find(library, 1, true) then return true end
    end
    return false
end

local function tag_themed(window)
    if window and is_themed(window) then
        hl.dispatch(hl.dsp.window.tag({ tag = "+themed", window = window }))
    end
end

hl.window_rule({ match = { tag = "themed" }, opacity = "1.0 override 1.0 override" })
hl.on("window.open", tag_themed)
-- Windows that were already open when the config is reloaded
for _, window in ipairs(hl.get_windows()) do tag_themed(window) end

-- Application window rules
hl.window_rule({ match = { class = "^(galculator)$" }, float = true, size = {400, 600} })
hl.window_rule({ match = { class = "^(zenity)$" }, float = true, border_size = 0 })
hl.window_rule({ match = { title = "^(iheartcams)$" }, float = true, size = {600, 300} })
hl.window_rule({ match = { title = "^(.*Network Manager.*)$" }, float = true })
for _, class in ipairs({ "soh.elf", "2s2h.elf" }) do
    hl.window_rule({ match = { class = "^(" .. class:gsub("%.", "\\.") .. ")$" }, fullscreen = true })
end
for _, namespace in ipairs({ "waybar", "quickshell" }) do
    hl.layer_rule({ match = { namespace = namespace }, blur = true, ignore_alpha = 0, blur_popups = true })
end
-- Use the same cached wallpaper blur as tiled windows, so the bar blends into ghostty
hl.layer_rule({ match = { namespace = "quickshell" }, xray = true })
hl.layer_rule({ match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.1, dim_around = true })
hl.layer_rule({ match = { namespace = "notifications" }, blur = true, ignore_alpha = 0 })
hl.layer_rule({ match = { namespace = "zen" }, blur_popups = true })

-- Gapless fullscreen, borders with multiple windows
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
for _, workspace in ipairs({ "w[tv1]", "f[1]" }) do
    hl.window_rule({ match = { float = false, workspace = workspace }, border_size = 0, rounding = 0 })
end
