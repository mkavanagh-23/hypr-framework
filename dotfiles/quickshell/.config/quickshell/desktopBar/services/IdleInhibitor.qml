pragma Singleton

import Quickshell

// Whether the computer is kept awake. A singleton, so the bars on all monitors share it
Singleton {
  property alias active: state.active

  // Stays on when the bar's config reloads, but not after a restart
  PersistentProperties {
    id: state

    reloadableId: "idleInhibitor"

    property bool active: false
  }
}
