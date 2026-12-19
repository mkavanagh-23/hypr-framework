pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Checks for pacman, AUR and flatpak updates.
// A singleton, so having multiple monitors doesn't repeat the checks and notifications
Singleton {
  id: root

  // Each has a source, name and version
  property var packages: []
  readonly property int count: packages.length

  // A refresh was requested during a check, which may have missed the latest changes
  property bool checkAgain: false

  function refresh() {
    if (checkProc.running) checkAgain = true
    else checkProc.running = true
  }

  // Open the interactive update script. Detached, so reloading the bar can't kill it halfway through
  function update() {
    Quickshell.execDetached(["ghostty", "--title=System update", "-e", Quickshell.env("HOME") + "/.scripts/update.sh"])
  }

  // Identifies an update, so a newer version of the same package counts as a new one
  function key(pkg) {
    return [pkg.source, pkg.name, pkg.version].join(" ")
  }

  function notifyNew(found, failed) {
    const known = knownFile.text().split("\n")
    const added = found.filter(pkg => !known.includes(key(pkg)))

    // Remember the updates of the sources that failed, so they aren't new once it works again
    const kept = known.filter(line => failed.includes(line.split(" ")[0]))
    knownFile.setText(found.map(key).concat(kept).join("\n"))
    if (added.length === 0) return

    const names = added.slice(0, 10).map(pkg => pkg.name)
    if (added.length > names.length) names.push("and " + (added.length - names.length) + " more")

    Quickshell.execDetached([
      "notify-send", "-a", "System updates", "-i", "system-software-update",
      added.length + (added.length === 1 ? " new update available" : " new updates available"),
      names.join("\n")
    ])
  }

  // The updates already notified about, one per line, so restarting the bar doesn't repeat them.
  // Cleared on logout, which gives a reminder at the next login
  FileView {
    id: knownFile

    path: Quickshell.env("XDG_RUNTIME_DIR") + "/quickshell-known-updates"
    blockLoading: true
    // Doesn't exist yet at the first check after login
    printErrors: false
  }

  Process {
    id: checkProc

    command: [Quickshell.shellPath("scripts/check-updates.sh")]
    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        const found = []
        const failed = []

        for (const line of this.text.split("\n")) {
          if (!line) continue

          const [source, name, version] = line.split("\t")
          if (name) found.push({ source: source, name: name, version: version ?? "" })
          else failed.push(source)
        }

        // Keep the last known updates of the sources that failed
        const kept = root.packages.filter(pkg => failed.includes(pkg.source))
        root.packages = found.concat(kept)
        root.notifyNew(found, failed)

        // Every 30 minutes, or sooner after a failure, such as no network yet at login
        updateTimer.interval = root.checkAgain ? 1000 : (failed.length > 0 ? 5 : 30) * 60 * 1000
        root.checkAgain = false
        updateTimer.restart()
      }
    }
  }

  Timer {
    id: updateTimer
    onTriggered: root.refresh()
  }

  // Called by the update script when it's done
  IpcHandler {
    target: "updates"

    function refresh(): void {
      root.refresh()
    }
  }
}
