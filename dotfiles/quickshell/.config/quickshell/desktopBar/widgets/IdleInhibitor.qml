import QtQuick
import Quickshell
import Quickshell.Wayland as Wayland
import qs.services as Services
import qs.theme

// Click to stop hypridle from locking, turning off the displays and suspending
Item {
  id: root

  readonly property bool active: Services.IdleInhibitor.active

  implicitWidth: idleIcon.implicitWidth
  implicitHeight: idleIcon.implicitHeight

  // Belongs to this bar's window. Every bar has one, so unplugging a monitor doesn't end it
  Wayland.IdleInhibitor {
    window: root.QsWindow.window
    enabled: root.active
  }

  Text {
    id: idleIcon

    // nf-md-eye and nf-md-eye_off_outline
    text: root.active ? "\u{F0208}" : "\u{F06D1}"
    color: root.active ? Theme.text : Theme.dim
    font.pixelSize: 18
  }

  HoverHandler {
    id: hover
  }

  TapHandler {
    onTapped: Services.IdleInhibitor.active = !Services.IdleInhibitor.active
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: root.active ? "Staying Awake\nClick to Allow Sleep" : "Sleeping When Idle\nClick to Stay Awake"
  }
}
