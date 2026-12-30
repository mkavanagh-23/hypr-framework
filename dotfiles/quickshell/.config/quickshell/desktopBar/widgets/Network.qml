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

  // Bytes per second, or -1 until it has been measured
  property real downloadRate: -1
  property real uploadRate: -1

  // The byte counters at the previous measurement, null before the first one
  property var lastTraffic: null

  function resetTraffic() {
    lastTraffic = null
    downloadRate = -1
    uploadRate = -1
  }

  function formatRate(rate) {
    if (rate < 0) return "…"
    if (rate < 1e3) return Math.round(rate) + " B/s"
    if (rate < 1e6) return (rate / 1e3).toFixed(1) + " kB/s"
    if (rate < 1e9) return (rate / 1e6).toFixed(1) + " MB/s"
    return (rate / 1e9).toFixed(1) + " GB/s"
  }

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

        // The old IPs and traffic don't apply to the new connection
        if (changed) {
          resetTraffic()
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

  // Bytes received and sent by each device since it came up
  FileView {
    id: trafficFile

    path: "/proc/net/dev"

    onLoaded: {
      // Only measure while the tooltip is shown. The file is also read once at startup
      if (!trafficTimer.running) return

      const line = text().split("\n").find(l => l.trim().startsWith(root.deviceName + ":"))
      if (!line) return

      // After the name: 8 columns about receiving, then 8 about sending, each starting with the bytes
      const columns = line.split(":")[1].trim().split(/\s+/).map(Number)
      const traffic = { time: Date.now(), received: columns[0], sent: columns[8] }
      const last = root.lastTraffic
      root.lastTraffic = traffic
      if (!last || traffic.time <= last.time) return

      // The counters start over when the device is reset
      const seconds = (traffic.time - last.time) / 1000
      root.downloadRate = Math.max(0, traffic.received - last.received) / seconds
      root.uploadRate = Math.max(0, traffic.sent - last.sent) / seconds
    }
  }

  // Measure the traffic every second, only while the tooltip is shown
  Timer {
    id: trafficTimer

    interval: 1000
    running: hover.hovered && root.connectionType !== "disconnected"
    repeat: true
    triggeredOnStart: true
    onTriggered: trafficFile.reload()
    onRunningChanged: if (!running) root.resetTraffic()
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
      lines.push("Download: " + root.formatRate(root.downloadRate))
      lines.push("Upload: " + root.formatRate(root.uploadRate))
      return lines.join("\n")
    }
  }
}
