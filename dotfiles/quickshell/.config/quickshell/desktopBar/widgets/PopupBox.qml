import QtQuick
import qs.theme

// Background shared by the tooltips and the tray menus, as see-through as the bar.
// Hyprland blurs what is behind it, see windowrules.lua
Rectangle {
  radius: 8
  color: Theme.bar
  border.width: 1
  border.color: Theme.border
}
