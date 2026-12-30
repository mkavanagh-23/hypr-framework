local dark = {
    background = 0x161617,
    active_border = 0xff6c6874,
    inactive_border = 0xff3b3b3e,
    shadow = "rgba(000000bb)",
}
local light = {
    background = 0xedebf0,
    active_border = 0xff6c6874,
    inactive_border = 0xffc4c0cb,
    shadow = "rgba(27272a55)",
}
local colors = require("lua.mode") == "light" and light or dark

-- ~/.scripts/theme-switch.sh loads this file again to switch without reloading the
-- whole config, which would turn a display that was disabled by the lid back on
hl.config({
    general = {
        col = { active_border = colors.active_border, inactive_border = colors.inactive_border },
    },
    decoration = {
        shadow = { color = colors.shadow },
    },
    misc = { background_color = colors.background },
})
