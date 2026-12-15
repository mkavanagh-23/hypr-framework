import Quickshell
import QtQuick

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

  Rectangle {
    anchors.fill: parent
    anchors.topMargin: tooltip.gap

    radius: 8
    color: "#E6161617"
    border.width: 1
    border.color: "#33cdd6f4"

    Text {
      id: label

      anchors.centerIn: parent
      text: tooltip.text
      color: "#cdd6f4"
    }
  }
}
