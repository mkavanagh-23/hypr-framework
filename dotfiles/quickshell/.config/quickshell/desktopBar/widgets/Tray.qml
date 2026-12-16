import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

RowLayout {
  spacing: 12

  // Take up no space when the tray is empty
  visible: SystemTray.items.values.length > 0

  Repeater {
    model: SystemTray.items

    MouseArea {
      id: trayItem

      required property var modelData

      implicitWidth: 18
      implicitHeight: 18
      hoverEnabled: true
      acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

      // Left click opens the app, right click opens its menu
      onClicked: event => {
        if (event.button === Qt.MiddleButton) {
          modelData.secondaryActivate()
        } else if (event.button === Qt.RightButton || modelData.onlyMenu) {
          if (modelData.hasMenu) menu.opened = true
        } else {
          modelData.activate()
        }
      }

      IconImage {
        anchors.fill: parent
        source: trayItem.modelData.icon
      }

      TrayMenu {
        id: menu

        menu: trayItem.modelData.menu

        anchor {
          item: trayItem
          edges: Edges.Bottom
          gravity: Edges.Bottom

          // Same distance from the bar as the tooltips
          margins.bottom: -16
        }
      }

      Tooltip {
        target: trayItem
        visible: trayItem.containsMouse && !menu.visible && text !== ""
        text: trayItem.modelData.tooltipTitle || trayItem.modelData.title
      }
    }
  }
}
