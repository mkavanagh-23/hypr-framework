import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.theme

// Tray menu styled like the tooltips. Submenus are nested copies of this component
PopupWindow {
  id: root

  required property var menu

  // Set to true to show the menu
  property bool opened: false

  // Entry whose submenu is open
  property var openEntry: null

  // Submenu window, when one is open
  property var openSubmenu: null

  // Set on submenus, since the top menu handles outside clicks for all of them
  property bool isSubmenu: false

  // This menu and every submenu open from it
  readonly property var openWindows: openSubmenu ? [root, ...openSubmenu.openWindows] : [root]

  // Keep the labels aligned when only some entries have an icon or a check mark
  readonly property bool hasIcons: opener.children.values.some(entry =>
    entry.icon !== "" || entry.buttonType !== QsMenuButtonType.None)

  // An entry was clicked, so every open menu should close
  signal activated()

  onActivated: if (!isSubmenu) opened = false

  onVisibleChanged: {
    if (!visible) {
      if (!isSubmenu) opened = false
      openEntry = null
    }
  }

  // Wait for the entries, so the menu does not flash empty
  visible: opened && opener.children.values.length > 0

  color: "transparent"
  implicitWidth: entries.implicitWidth + 12
  implicitHeight: entries.implicitHeight + 12

  // Close when clicking outside the menu. The grab only works once the window is on screen,
  // which is slightly later than `visible`
  HyprlandFocusGrab {
    active: root.backingWindowVisible && !root.isSubmenu
    windows: root.openWindows
    onCleared: root.opened = false
  }

  QsMenuOpener {
    id: opener

    menu: root.opened ? root.menu : null
  }

  PopupBox {
    anchors.fill: parent
    focus: true

    Keys.onEscapePressed: if (!root.isSubmenu) root.opened = false

    ColumnLayout {
      id: entries

      anchors {
        fill: parent
        margins: 6
      }

      spacing: 2

      Repeater {
        model: opener.children

        Item {
          id: entry

          required property var modelData

          readonly property bool active: hover.hovered && modelData.enabled
          readonly property bool submenuOpen: root.openEntry === modelData

          Layout.fillWidth: true
          implicitWidth: modelData.isSeparator ? 0 : row.implicitWidth + 20
          implicitHeight: modelData.isSeparator ? 7 : row.implicitHeight + 10

          HoverHandler {
            id: hover

            // Hovering an entry opens its submenu and closes any other
            onHoveredChanged: {
              if (!hovered || entry.modelData.isSeparator) return
              root.openEntry = entry.modelData.hasChildren && entry.modelData.enabled
                ? entry.modelData : null
            }
          }

          TapHandler {
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            enabled: entry.modelData.enabled && !entry.modelData.isSeparator

            onTapped: {
              if (entry.modelData.hasChildren) {
                root.openEntry = entry.modelData
              } else {
                entry.modelData.triggered()
                root.activated()
              }
            }
          }

          // Separator line
          Rectangle {
            visible: entry.modelData.isSeparator
            anchors.centerIn: parent
            width: parent.width - 12
            height: 1
            color: Theme.border
          }

          // Highlight
          Rectangle {
            visible: !entry.modelData.isSeparator
            anchors.fill: parent
            radius: 5
            color: entry.active || entry.submenuOpen ? Theme.hover : "transparent"
          }

          RowLayout {
            id: row

            visible: !entry.modelData.isSeparator
            opacity: entry.modelData.enabled ? 1 : 0.4
            spacing: 8

            anchors {
              fill: parent
              leftMargin: 10
              rightMargin: 10
            }

            // Check mark, radio button or icon
            Item {
              visible: root.hasIcons
              implicitWidth: 16
              implicitHeight: 16

              Text {
                anchors.centerIn: parent
                visible: entry.modelData.buttonType !== QsMenuButtonType.None

                text: {
                  const checked = entry.modelData.checkState !== Qt.Unchecked
                  if (entry.modelData.buttonType === QsMenuButtonType.RadioButton) {
                    return checked ? "\u{F043E}" : "\u{F043D}"
                  }
                  return checked ? "\u{F0132}" : "\u{F0131}"
                }

                color: Theme.text
                font.pixelSize: 16
              }

              IconImage {
                anchors.fill: parent
                visible: entry.modelData.buttonType === QsMenuButtonType.None && entry.modelData.icon !== ""
                source: entry.modelData.icon

                // Symbolic icons come in one fixed color, meant to be replaced by the text color.
                // Colorizing multiplies the colors, so the contrast and brightness make the icon white first
                layer.enabled: entry.modelData.icon.endsWith("-symbolic")
                layer.effect: MultiEffect {
                  contrast: -1
                  brightness: 0.5
                  colorization: 1
                  colorizationColor: Theme.text
                }
              }
            }

            Text {
              Layout.fillWidth: true
              Layout.maximumWidth: 400
              text: entry.modelData.text
              elide: Text.ElideRight
              color: Theme.text
            }

            // Submenu arrow
            Text {
              visible: entry.modelData.hasChildren
              text: "\u{F0142}"
              color: Theme.text
            }
          }

          // Loaded by URL because a component cannot contain itself directly
          Loader {
            id: submenu

            active: entry.modelData.hasChildren

            Component.onCompleted: {
              if (entry.modelData.hasChildren) load()
            }
            onActiveChanged: {
              if (active) load()
            }

            function load() {
              setSource("TrayMenu.qml", { menu: entry.modelData, isSubmenu: true })
            }

            onLoaded: {
              item.anchor.item = entry
              item.anchor.edges = Edges.Top | Edges.Right
              item.anchor.gravity = Edges.Bottom | Edges.Right
              item.anchor.adjustment = PopupAdjustment.Flip | PopupAdjustment.Slide
              item.opened = Qt.binding(() => entry.submenuOpen)
            }

            Connections {
              target: submenu.item

              function onActivated() {
                root.activated()
              }

              function onBackingWindowVisibleChanged() {
                if (submenu.item.backingWindowVisible) {
                  root.openSubmenu = submenu.item
                } else if (root.openSubmenu === submenu.item) {
                  root.openSubmenu = null
                }
              }
            }
          }
        }
      }
    }
  }
}
