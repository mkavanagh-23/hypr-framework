import Quickshell
import QtQuick
import qs.theme

// Tooltip shown below `target`. It needs its own window because the bar is too short to hold it
PopupWindow {
  id: tooltip

  required property Item target
  property string text: ""

  // Space between the widget and the tooltip, enough to clear the bottom of the bar
  readonly property int gap: 16

  anchor {
    item: target
    edges: Edges.Bottom
    gravity: Edges.Bottom
  }

  color: "transparent"
  implicitWidth: label.implicitWidth + 20
  implicitHeight: label.implicitHeight + 12 + gap

  // Let the mouse pass through
  mask: Region {}

  PopupBox {
    anchors.fill: parent
    anchors.topMargin: tooltip.gap

    Text {
      id: label

      anchors.centerIn: parent
      text: tooltip.text
      // Names from outside, such as SSIDs, must not be read as HTML
      textFormat: Text.PlainText
      color: Theme.text
    }
  }
}
