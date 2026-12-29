pragma Singleton

import QtQuick
import Quickshell

// OldWorld colors shared by the bar and its widgets, matching the ghostty theme
Singleton {
  readonly property color background: "#161617"
  readonly property color text: "#c9c7cd"
  // Icons that are off, muted or disconnected, and secondary text. Was @subtext4 in waybar
  readonly property color dim: "#6c6874"
  readonly property color red: "#ea83a5"
  readonly property color orange: "#f5a191"
  readonly property color yellow: "#e6b99d"
  readonly property color green: "#90b99f"
  readonly property color blue: "#9ca2cf"

  // Same opacity as background-opacity in the ghostty config
  readonly property color bar: Qt.alpha(background, 0.5412)
  readonly property color popup: Qt.alpha(background, 0.9)

  // Popup borders and menu separators
  readonly property color border: Qt.alpha(text, 0.2)
  readonly property color hover: Qt.alpha(text, 0.15)
  readonly property color focused: "#27272a"
}
