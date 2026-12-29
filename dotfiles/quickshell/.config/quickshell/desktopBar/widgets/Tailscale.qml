import Quickshell
import Quickshell.Io
import QtQuick
import qs.theme

Item {
  id: root

  // "Running" when connected, "Stopped" when disconnected, empty when tailscaled can't be reached
  property string backendState: ""
  readonly property bool connected: backendState === "Running"

  // Device, IP, exit node and so on, shown in the tooltip
  property string details: ""

  implicitWidth: icon.implicitWidth
  implicitHeight: icon.implicitHeight

  // Get the connection status
  Process {
    id: statusProc

    command: ["tailscale", "status", "--json"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        let status = {}

        try {
          status = JSON.parse(this.text)
        } catch (e) {
          // No JSON is printed when tailscaled isn't running
        }

        const self = status.Self || {}
        const peers = Object.values(status.Peer || {})
        const exitNode = peers.find(peer => peer.ExitNode)
        // DNS names end with a dot
        const dnsName = (self.DNSName || "").replace(/\.$/, "")

        const lines = []
        lines.push("Device: " + (dnsName || self.HostName || "unknown"))
        lines.push("IP: " + ((status.TailscaleIPs || [])[0] || "unavailable"))
        if (exitNode) lines.push("Exit node: " + exitNode.HostName)
        lines.push("Peers online: " + peers.filter(peer => peer.Online).length + "/" + peers.length)

        root.details = lines.join("\n")
        root.backendState = status.BackendState || ""
      }
    }
  }

  // Connect or disconnect, then show the result without waiting for the timer.
  // Needs the user to be the operator: sudo tailscale set --operator=$USER
  Process {
    id: toggleProc

    stderr: StdioCollector {
      id: toggleError
    }

    onExited: exitCode => {
      if (exitCode !== 0) {
        Quickshell.execDetached(["notify-send", "-u", "critical", "Tailscale", toggleError.text.trim() || "Could not change the connection"])
      }

      statusProc.running = true
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: statusProc.running = true
  }

  // The Tailscale logo, which Nerd Fonts doesn't have: a 3x3 grid of dots with a brighter "T"
  Grid {
    id: icon

    columns: 3
    spacing: 2

    Repeater {
      model: 9

      Rectangle {
        required property int index

        width: 4
        height: 4
        radius: 2
        color: root.connected ? Theme.green : Theme.text
        opacity: [3, 4, 5, 7].includes(index) ? 1 : 0.4
      }
    }
  }

  HoverHandler {
    id: hover
  }

  TapHandler {
    onTapped: {
      if (toggleProc.running) return

      // The timeout stops "up" from waiting forever, such as when logged out
      toggleProc.command = root.connected ? ["tailscale", "down"] : ["tailscale", "up", "--timeout=10s"]
      toggleProc.running = true
    }
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: {
      if (root.connected) return "Tailscale Connected\n" + root.details
      if (root.backendState === "") return "Tailscale Unavailable\ntailscaled is not running"
      if (root.backendState === "NeedsLogin") return "Tailscale Logged Out\nRun 'tailscale login'"
      return "Tailscale Disconnected\nClick to Connect"
    }
  }
}
