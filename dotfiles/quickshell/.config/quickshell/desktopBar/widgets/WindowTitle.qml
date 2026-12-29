import QtQuick
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme

Text {
  // The screen this bar is on
  required property var screen

  // Only show the title on the focused monitor
  visible: Hyprland.focusedMonitor === Hyprland.monitorFor(screen)

  text: ToplevelManager.activeToplevel?.title ?? ""
  textFormat: Text.PlainText
  elide: Text.ElideRight
  maximumLineCount: 1
  color: Theme.text
}
