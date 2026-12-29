import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
  id: root

  readonly property bool headphonesConnected: Bluetooth.devices.values.some(device =>
    device.connected && (device.icon === "audio-headset" || device.icon === "audio-headphones"))

  // Blueman is only shown while Bluetooth headphones are connected
  function isShown(item) {
    return item.id !== "blueman" || headphonesConnected
  }

  spacing: 12

  // Take up no space when no icons are shown
  visible: SystemTray.items.values.some(item => isShown(item))

  Repeater {
    model: SystemTray.items

    MouseArea {
      id: trayItem

      required property var modelData

      readonly property bool isBlueman: modelData.id === "blueman"

      visible: root.isShown(modelData)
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
        visible: !trayItem.isBlueman
        source: trayItem.isBlueman ? "" : trayItem.modelData.icon
      }

      // Blueman gets a glyph instead of its own icon, to match the other modules
      Text {
        anchors.centerIn: parent
        visible: trayItem.isBlueman
        text: "\u{F0970}"
        color: Theme.text
        font.pixelSize: 23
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
