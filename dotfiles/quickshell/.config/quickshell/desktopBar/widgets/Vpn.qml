import Quickshell
import Quickshell.Io
import QtQuick
import qs.theme

Item {
  id: root

  property bool connected: false

  // Server, IP, uptime and so on, shown in the tooltip
  property string details: ""

  readonly property string scripts: Quickshell.env("HOME") + "/.scripts/"

  implicitWidth: vpnIcon.implicitWidth
  implicitHeight: vpnIcon.implicitHeight

  // Get the connection status
  Process {
    id: statusProc

    command: ["nordvpn", "status"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        // Keep only the "Name: value" lines, without notices such as available updates
        const lines = this.text.split(/[\r\n]+/).map(line => line.trim()).filter(line => /^[A-Z][\w ]*: /.test(line))

        root.connected = lines.includes("Status: Connected")
        root.details = lines.filter(line => !line.startsWith("Status:")).join("\n")
      }
    }
  }

  // Connect or disconnect, then show the result without waiting for the timer
  Process {
    id: toggleProc

    command: [root.scripts + "vpn-toggle.sh"]
    onExited: statusProc.running = true
  }

  // Pick a country and city in rofi, or disconnect
  Process {
    id: connectProc

    command: [root.scripts + "vpn-connect.sh"]
    onExited: statusProc.running = true
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: statusProc.running = true
  }

  Text {
    id: vpnIcon

    // nf-md-shield_lock and nf-md-shield_lock_open_outline
    text: root.connected ? "\u{F099D}" : "\u{F199B}"
    color: root.connected ? Theme.green : Theme.text
    font.pixelSize: 18
  }

  HoverHandler {
    id: hover
  }

  TapHandler {
    onTapped: toggleProc.running = true
  }

  TapHandler {
    acceptedButtons: Qt.RightButton
    onTapped: connectProc.running = true
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: root.connected ? "VPN Connected\n" + root.details : "VPN Disconnected\nClick to Connect"
  }
}
