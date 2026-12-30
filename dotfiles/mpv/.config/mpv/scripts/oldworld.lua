-- OldWorld colors for the controls, messages and menus, following the dark or light mode.
-- The bars around a video are left black on purpose: don't set background, background-color
-- or border-background here

local utils = require("mp.utils")

local mode_file = os.getenv("HOME") .. "/.local/state/oldworld/mode"

local themes = {
    dark = {
        background = "#161617", selected = "#27272a", text = "#c9c7cd",
        dim = "#6c6874", accent = "#f5a191", match = "#92a2d5",
        -- 0 is solid, 255 invisible. This is the usual 54%
        controls_alpha = 117,
    },
    light = {
        background = "#edebf0", selected = "#c4c0cb", text = "#27272a",
        dim = "#6c6874", accent = "#8f3f30", match = "#3c539d",
        controls_alpha = 89, -- 65%
    },
}

local function apply(c)
    -- Messages, such as the volume, and the text and background of menus
    mp.set_property("osd-color", c.text)
    mp.set_property("osd-outline-color", c.background)
    mp.set_property("osd-selected-color", c.accent)
    mp.set_property("osd-selected-outline-color", c.background)

    local options = {
        ["osc-background_color"] = c.background,
        ["osc-boxalpha"] = c.controls_alpha,
        ["osc-floatingalpha"] = c.controls_alpha,
        ["osc-timecode_color"] = c.accent,
        ["osc-title_color"] = c.text,
        ["osc-buttons_color"] = c.text,
        ["osc-small_buttonsL_color"] = c.text,
        ["osc-small_buttonsR_color"] = c.text,
        ["osc-top_buttons_color"] = c.text,
        ["osc-held_element_color"] = c.dim,
        ["osc-time_pos_color"] = c.text,
        ["osc-time_pos_outline_color"] = c.background,
        ["console-background_alpha"] = 20,
        ["console-focused_color"] = c.text,
        ["console-focused_back_color"] = c.selected,
        ["console-match_color"] = c.match,
        ["context_menu-focused_color"] = c.text,
        ["context_menu-focused_back_color"] = c.selected,
        ["context_menu-disabled_color"] = c.dim,
    }
    for name, value in pairs(options) do
        mp.commandv("change-list", "script-opts", "append", name .. "=" .. value)
    end
end

local function read_mode()
    local file = io.open(mode_file)
    if not file then return "dark" end
    local mode = file:read("l")
    file:close()
    return mode == "light" and "light" or "dark"
end

local current, last_change
local function update()
    local info = utils.file_info(mode_file)
    local change = info and info.mtime or 0
    if change == last_change then return end
    last_change = change

    local mode = read_mode()
    if mode ~= current then
        current = mode
        apply(themes[mode])
    end
end

update()
mp.add_periodic_timer(1, update)

-- Hyprland can't blur the video, as it's inside mpv's own window. A shader does it instead,
-- and is only loaded while the control bar covers part of the video
local shader = "~~/shaders/bar-blur.glsl"
local blur_height = 0

-- Makes the controls report their height only while they are showing
mp.commandv("change-list", "script-opts", "append", "osc-dynamic_margins=yes")

local function update_blur()
    local window = mp.get_property_native("osd-dimensions")
    local margins = mp.get_property_native("user-data/osc/margins")
    if not window or window.h == 0 then return end

    -- The bar is drawn 2 of its 56 units lower than the height it reports
    local bar = (margins and margins.b or 0) * window.h * 54 / 56
    -- The black bars. Negative when the video is zoomed in past the window
    local top, bottom = math.max(window.mt, 0), math.max(window.mb, 0)
    local height = math.max(0, (bar - bottom) / (window.h - top - bottom))
    if height == blur_height then return end

    if height > 0 then
        mp.commandv("change-list", "glsl-shader-opts", "append", ("bar_height=%.5f"):format(height))
    end
    if (height > 0) ~= (blur_height > 0) then
        mp.commandv("change-list", "glsl-shaders", height > 0 and "append" or "remove", shader)
    end
    blur_height = height
end

mp.observe_property("osd-dimensions", "native", update_blur)
mp.observe_property("user-data/osc/margins", "native", update_blur)
