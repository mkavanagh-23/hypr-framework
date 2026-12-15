import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.widgets

Scope {
  Variants {
    // Variants Quickshell.screens to create separate instance for each monitor
    model: Quickshell.screens

    // Create the panel window for the bar
    PanelWindow {
      required property var modelData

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
        color: "#8A161617"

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

        // Focused window title, centered in the space between the workspaces and the clock
        WindowTitle {
          screen: modelData

          anchors {
            left: leftModules.right
            right: centerModules.left
            verticalCenter: parent.verticalCenter
            leftMargin: 20
            rightMargin: 20
          }

          horizontalAlignment: Text.AlignHCenter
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

        // Tray, centered in the space between the clock and the right modules
        Item {
          anchors {
            left: centerModules.right
            right: rightModules.left
            top: parent.top
            bottom: parent.bottom
          }

          Tray {
            anchors.centerIn: parent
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
          Network {}
          Volume {}
          Battery {}
        }
      }
    }
  }
}
