-- "light" or "dark", as saved by ~/.scripts/theme-switch.sh. Dark if it was never set
local file = io.open(os.getenv("HOME") .. "/.local/state/oldworld/mode")
local mode = file and file:read("l")
if file then file:close() end
return mode == "light" and "light" or "dark"
