pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// OldWorld colors shared by the bar and its widgets, matching the ghostty themes.
// Follows the mode saved by ~/.scripts/theme-switch.sh, dark if it was never set
Singleton {
  id: root

  property bool light: false

  readonly property color background: light ? "#edebf0" : "#161617"
  readonly property color text: light ? "#27272a" : "#c9c7cd"
  // Icons that are off, muted or disconnected, and secondary text. Was @subtext4 in waybar
  readonly property color dim: "#6c6874"
  readonly property color red: light ? "#973254" : "#ea83a5"
  readonly property color orange: light ? "#8f3f30" : "#f5a191"
  readonly property color yellow: light ? "#7e4a2a" : "#e6b99d"
  readonly property color green: light ? "#3c5f48" : "#90b99f"
  readonly property color blue: light ? "#3c539d" : "#9ca2cf"

  // Same opacity as background-opacity in the ghostty config.
  // Light needs more, or the wallpaper behind it makes the text hard to read
  readonly property color bar: Qt.alpha(background, light ? 0.65 : 0.5412)
  readonly property color popup: Qt.alpha(background, 0.9)

  // Popup borders and menu separators
  readonly property color border: Qt.alpha(text, 0.2)
  readonly property color hover: Qt.alpha(text, 0.15)
  // Focused workspace. See-through in light mode, so it's darker than the bar over any wallpaper
  readonly property color focused: light ? Qt.alpha(text, 0.25) : "#27272a"

  function toggle() {
    Quickshell.execDetached([Quickshell.env("HOME") + "/.scripts/theme-switch.sh", "toggle"])
  }

  FileView {
    path: Quickshell.env("HOME") + "/.local/state/oldworld/mode"
    // Read before the bar is drawn, so it doesn't flash dark at login
    blockLoading: true
    // Doesn't exist until the theme is first switched
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.light = text().trim() === "light"
  }
}
