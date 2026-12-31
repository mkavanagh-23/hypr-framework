-- Windows are opaque. Apps that look see-through draw a see-through background themselves

-- Blur behind the bar, menus and notifications. The bar uses the same cached wallpaper blur
-- as tiled windows (xray), so it blends into ghostty
hl.layer_rule({ match = { namespace = "quickshell" }, blur = true, ignore_alpha = 0, blur_popups = true, xray = true })
hl.layer_rule({ match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.1, dim_around = true })
hl.layer_rule({ match = { namespace = "notifications" }, blur = true, ignore_alpha = 0 })

-- Gapless fullscreen, borders with multiple windows
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
for _, workspace in ipairs({ "w[tv1]", "f[1]" }) do
    hl.window_rule({ match = { float = false, workspace = workspace }, border_size = 0, rounding = 0 })
end

-- Zen maximizes new windows shortly after opening them, which would cover the floating size below.
-- This can't match on Bitwarden's title, as that's set too late
hl.window_rule({ match = { class = "zen" }, suppress_event = "maximize" })

-- Float Bitwarden's login window. Zen only sets its title after opening, when it's too late for
-- a window rule. Only new windows count, so a Bitwarden tab doesn't float the whole browser
local new_zen_windows = {}
hl.on("window.open", function(window)
    if not window or window.class ~= "zen" then return end
    local address = window.address
    new_zen_windows[address] = true
    hl.timer(function() new_zen_windows[address] = nil end, { timeout = 5000, type = "oneshot" })
end)
hl.on("window.title", function(window)
    if not window or not new_zen_windows[window.address] then return end
    if not window.title:find("Extension: (Bitwarden", 1, true) then return end
    new_zen_windows[window.address] = nil
    hl.dispatch(hl.dsp.window.float({ action = "enable", window = window }))
    hl.dispatch(hl.dsp.window.resize({ x = 480, y = 720, window = window }))
    hl.dispatch(hl.dsp.window.center({ window = window }))
end)
