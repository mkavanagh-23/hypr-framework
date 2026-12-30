pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// State of the bedroom lights, from Home Assistant through ~/.scripts/lights.sh.
// A singleton, so having multiple monitors doesn't repeat the requests
Singleton {
  id: root

  // False when Home Assistant can't be reached, such as away from home without Tailscale
  property bool available: false

  // "on", "off", or something else such as "unavailable"
  property string left: ""
  property string right: ""

  readonly property bool on: left === "on" || right === "on"
  readonly property bool known: [left, right].every(state => state === "on" || state === "off")

  readonly property string script: Quickshell.env("HOME") + "/.scripts/lights.sh"

  function toggle() {
    if (!toggleProc.running) toggleProc.running = true
  }

  // Returns false when there is no state in the output, as the script failed
  function update(output) {
    try {
      const state = JSON.parse(output)
      left = state.left
      right = state.right
      return true
    } catch (e) {
      return false
    }
  }

  Process {
    id: statusProc

    command: [root.script, "status"]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        // Would be the state from before the click
        if (!toggleProc.running) root.available = root.update(this.text)
      }
    }
  }

  Process {
    id: toggleProc

    command: [root.script, "toggle"]

    stdout: StdioCollector {
      onStreamFinished: root.update(this.text)
    }

    stderr: StdioCollector {
      id: toggleError
    }

    onExited: exitCode => {
      if (exitCode !== 0) {
        Quickshell.execDetached(["notify-send", "-u", "critical", "Bedroom lights", toggleError.text.trim() || "Could not change the lights"])
      }
    }
  }

  // Also catches changes made elsewhere, such as in the Home Assistant app
  Timer {
    interval: 10000
    running: true
    repeat: true
    onTriggered: statusProc.running = true
  }
}
