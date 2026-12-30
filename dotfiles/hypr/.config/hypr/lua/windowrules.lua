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
