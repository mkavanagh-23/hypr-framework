-- Makes the oldworld colorscheme follow ~/.scripts/theme-switch.sh, also while Neovim is open.
-- The plugin only has dark variants, so light mode swaps in this palette
local M = {}

local state_dir = vim.env.HOME .. "/.local/state/oldworld"

local light = {
  bg = "#edebf0",
  fg = "#27272a",
  subtext1 = "#3f3c46",
  subtext2 = "#56525e",
  subtext3 = "#625e6a",
  subtext4 = "#6c6874",
  bg_dark = "#e3e0e7",
  black = "#dbd8e0",
  red = "#973254",
  green = "#3c5f48",
  yellow = "#7e4a2a",
  purple = "#5c4b94",
  magenta = "#933171",
  orange = "#8f3f30",
  blue = "#3c539d",
  cyan = "#375d61",
  gray0 = "#f7f6f9",
  gray1 = "#e3e0e7",
  gray2 = "#d5d1da",
  gray3 = "#c9c5d0",
  gray4 = "#c0bbc8",
  gray5 = "#8b8693",
  none = "NONE",
}

local function read_mode()
  local file = io.open(state_dir .. "/mode")
  local mode = file and file:read("l")
  if file then file:close() end
  return mode == "light" and "light" or "dark"
end

-- Replaces the plugin's own function, which always sets a dark background.
-- colors/oldworld.lua calls it, so :colorscheme oldworld works as usual
local function colorscheme()
  M.mode = read_mode()

  -- These modules read the palette once, when they are loaded
  for name in pairs(package.loaded) do
    if name == "oldworld.palette" or name == "oldworld.terminal" or name == "oldworld.highlights"
        or vim.startswith(name, "oldworld.groups.") then
      package.loaded[name] = nil
    end
  end
  if M.mode == "light" then package.loaded["oldworld.palette"] = light end

  vim.cmd("hi clear")
  vim.o.background = M.mode
  vim.o.termguicolors = true
  vim.g.colors_name = "oldworld"
  require("oldworld.highlights").setup()
  -- Shows the terminal's background
  vim.cmd("highlight Normal ctermbg=none guibg=none")
end

function M.setup()
  require("oldworld").colorscheme = colorscheme
  vim.cmd.colorscheme("oldworld")

  -- The switcher replaces the mode file, so watch its directory instead of the file
  vim.fn.mkdir(state_dir, "p")
  M.watcher = vim.uv.new_fs_event()
  if not M.watcher then return end
  M.watcher:start(state_dir, {}, vim.schedule_wrap(function()
    if read_mode() ~= M.mode then vim.cmd.colorscheme("oldworld") end
  end))
end

return M
