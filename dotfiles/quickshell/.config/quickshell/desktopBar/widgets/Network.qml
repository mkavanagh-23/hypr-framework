import Quickshell
import Quickshell.Io
import QtQuick
import qs.theme

Item {
  id: root

  implicitWidth: networkText.implicitWidth
  implicitHeight: networkText.implicitHeight

  property string connectionType: "disconnected"
  property string connectionName: ""
  property string deviceName: ""
  property int wifiSignal: 0
  property string ssid: ""

  // Shown in the tooltip
  property string localIp: ""
  property string publicIp: ""

  // Look up the IPs, keeping the previous ones on screen until the new ones arrive
  function refreshIps() {
    if (connectionType === "disconnected") return

    localIpProc.running = true
    publicIpProc.running = true
  }

  // Get the connected network
  Process {
    id: networkProc

    command: [
      "nmcli",
      "-t",
      "-f",
      "DEVICE,TYPE,STATE,CONNECTION",
      "device"
    ]

    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        let newType = "disconnected"
        let newName = ""
        let newDevice = ""

        const lines = this.text.trim().split("\n")

        for (const line of lines) {
          const parts = line.split(":")

          if (parts.length < 4) {
            continue
          }
          
          const device = parts[0]
          const type = parts[1]
          const state = parts[2]
          const connection = parts.slice(3).join(":")

          if (state !== "connected") {
            continue
          }

          if (type === "ethernet") {
            newType = "ethernet"
            newName = connection
            newDevice = device
          } else if (type === "wifi" && newType !== "ethernet") {
            newType = "wifi"
            newName = connection
            newDevice = device
          }
        }

        const changed = newDevice !== deviceName || newName !== connectionName

        connectionType = newType
        connectionName = newName
        deviceName = newDevice

        // The old IPs don't apply to the new connection
        if (changed) {
          localIp = ""
          publicIp = ""
          if (hover.hovered) refreshIps()
        }
      }
    }
  }

  // Get the wifi signal strength
  Process {
    id: wifiProc

    command: [
      "nmcli",
      "-t",
      "-f",
      "IN-USE,SIGNAL,SSID",
      "device",
      "wifi"
    ]

    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        wifiSignal = 0
        let newSsid = ""

        const lines = this.text.trim().split("\n")

        for (const line of lines) {
          const parts = line.split(":")

          if (parts.length >= 2 && parts[0] === "*") {
            wifiSignal = parseInt(parts[1])
            // nmcli escapes colons and backslashes
            newSsid = parts.slice(2).join(":").replace(/\\(.)/g, "$1")
            break
          }
        }

        ssid = newSsid
      }
    }
  }

  // Get the local IP with its subnet, e.g. 192.168.1.2/24
  Process {
    id: localIpProc

    command: ["nmcli", "-g", "IP4.ADDRESS", "device", "show", root.deviceName]

    stdout: StdioCollector {
      // Multiple addresses are separated by " | "
      onStreamFinished: localIp = this.text.trim().split(" | ")[0] || "unavailable"
    }
  }

  // Get the public IP, only when the tooltip is shown
  Process {
    id: publicIpProc

    command: ["curl", "-4", "-sf", "--max-time", "5", "https://api.ipify.org"]

    stdout: StdioCollector {
      onStreamFinished: publicIp = this.text.trim() || "unavailable"
    }
  }

  // Run processes on a timer
  Timer {
    interval: 5000
    running: true
    repeat: true

    onTriggered: {
      networkProc.running = true
      wifiProc.running = true
    }
  }

  Text {
    id: networkText
    text: {
      if (connectionType === "ethernet") {
        return "󰈀"
      }

      if (connectionType === "wifi") {
        if (wifiSignal >= 80) return "󰤨"
        if (wifiSignal >= 60) return "󰤥"
        if (wifiSignal >= 40) return "󰤢"
        if (wifiSignal >= 20) return "󰤟"
        return "󰤯"
      }

      return "󰤭"
    }
    color: root.connectionType === "disconnected" ? Theme.dim : Theme.text
  }

  HoverHandler {
    id: hover

    onHoveredChanged: {
      if (hovered) root.refreshIps()
    }
  }

  // Floats because of the title, see windowrules.lua.
  // The delay lets the window reach its final size before nmtui draws
  TapHandler {
    onTapped: Quickshell.execDetached([
      Quickshell.env("TERMINAL") || "ghostty", "--title=Network Manager", "-e", "sh", "-c", "sleep 0.2; exec nmtui"
    ])
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: {
      if (root.connectionType === "disconnected") return "Disconnected"

      const lines = []
      if (root.connectionType === "wifi") lines.push("SSID: " + (root.ssid || "…"))
      lines.push("Local IP: " + (root.localIp || "…"))
      lines.push("Public IP: " + (root.publicIp || "…"))
      return lines.join("\n")
    }
  }
}
