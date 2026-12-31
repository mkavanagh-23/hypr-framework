import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
  spacing: 6

  Repeater {
    model: Hyprland.workspaces

    Rectangle {
      id: workspace

      required property var modelData

      readonly property bool special: modelData.name.startsWith("special")

      // One entry per app, however many windows it has open
      readonly property var apps: {
        const ids = modelData.toplevels.values
          .map(t => t.wayland?.appId || t.lastIpcObject?.class || "")
          .filter(id => id !== "")

        return [...new Set(ids)]
      }

      function activate() {
        if (!special) {
          modelData.activate()
          return
        }

        // "special:magic" -> "magic"
        const name = modelData.name.split(":").slice(1).join(":")

        Hyprland.dispatch(Hyprland.usingLua
          ? `hl.dsp.workspace.toggle_special(${JSON.stringify(name)})`
          : `togglespecialworkspace ${name}`)
      }

      implicitWidth: content.implicitWidth + 16
      implicitHeight: 28
      radius: 8

      color: modelData.focused ? Theme.focused : hover.hovered ? Theme.hover : "transparent"

      Behavior on color {
        ColorAnimation { duration: 120 }
      }

      HoverHandler {
        id: hover
      }

      TapHandler {
        onTapped: workspace.activate()
      }

      RowLayout {
        id: content

        anchors.centerIn: parent
        spacing: 6

        Text {
          text: workspace.special ? "S" : workspace.modelData.name
          textFormat: Text.PlainText
          color: Theme.text
          font.bold: workspace.modelData.focused
        }

        Repeater {
          model: workspace.apps

          Item {
            id: app

            required property string modelData

            // Empty when the icon theme has no icon for this app
            readonly property string icon: {
              // Look icons up again once the desktop entries have loaded
              DesktopEntries.applications.values

              // Some apps only match by the last part, like "sh.cider.cider" for cider.desktop
              const entry = DesktopEntries.heuristicLookup(modelData)
                || DesktopEntries.heuristicLookup(modelData.split(".").pop())
              const name = entry?.icon || modelData
              return Quickshell.iconPath(name, true)
            }

            implicitWidth: 18
            implicitHeight: 18

            IconImage {
              anchors.fill: parent
              visible: app.icon !== ""
              source: app.icon
            }

            // Generic icon for apps without one
            Text {
              anchors.centerIn: parent
              visible: app.icon === ""
              text: "\u{F08C6}"
              color: Theme.text
              font.pixelSize: 16
            }
          }
        }
      }
    }
  }
}
