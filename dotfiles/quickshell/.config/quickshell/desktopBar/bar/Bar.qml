import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.widgets
import qs.theme

Scope {
  Variants {
    // Variants Quickshell.screens to create separate instance for each monitor
    model: Quickshell.screens

    // Create the panel window for the bar
    PanelWindow {
      id: bar

      required property var modelData

      // Space between the workspaces and the title, and between the tray and the right modules
      readonly property int moduleGap: 36

      screen: modelData

      color: "transparent"

      anchors {
        top: true
        left: true
        right: true
      }

      implicitHeight: 42

      Rectangle {
        anchors.fill: parent
        color: Theme.bar

        // Left modules
        RowLayout {
          id: leftModules

          anchors {
            left: parent.left
            verticalCenter: parent.verticalCenter
            leftMargin: 20
          }

          spacing: 10
          
          // workspaces go here
          HyprlandWorkspaces {}
        }

        // Focused window title, next to the workspaces and cut off before the clock
        WindowTitle {
          screen: modelData

          anchors {
            left: leftModules.right
            right: centerModules.left
            verticalCenter: parent.verticalCenter
            leftMargin: bar.moduleGap
            rightMargin: 20
          }
        }

        // Center Modules
        RowLayout {
          id: centerModules

          anchors {
            centerIn: parent
          }

          spacing: 10
          
          Clock {}
        }

        // Now playing and the tray, next to the right modules.
        // A layout, so the gaps close up when either one is hidden
        RowLayout {
          // Grow with the track title, up to the clock
          width: Math.min(implicitWidth, rightModules.x - bar.moduleGap
            - (centerModules.x + centerModules.width + bar.moduleGap))

          anchors {
            right: rightModules.left
            verticalCenter: parent.verticalCenter
            rightMargin: bar.moduleGap
          }

          spacing: bar.moduleGap

          // Only the title gives way when space runs out
          Media {
            Layout.fillWidth: true
          }

          Tray {
            Layout.fillWidth: false
          }
        }

        //Right Modules
        RowLayout {
          id: rightModules

          anchors {
            right: parent.right
            verticalCenter: parent.verticalCenter
            rightMargin: 20
          }

          spacing: 20
          
          // right widgets go here
          Updates {}
          Weather {}
          Vpn {}
          Tailscale {}
          Network {}
          Microphone {}
          Volume {}
          Brightness {}
          Battery {}
          IdleInhibitor {}
        }
      }
    }
  }
}
