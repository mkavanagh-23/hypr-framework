import QtQuick
import qs.services as Services
import qs.theme

Item {
  id: root

  // Most packages to list in the tooltip, so it fits on the screen
  readonly property int maxListed: 30

  visible: Services.Updates.count > 0
  implicitWidth: content.implicitWidth
  implicitHeight: content.implicitHeight

  Row {
    id: content

    spacing: 6

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "\u{F06B0}"
      color: Theme.text
      font.pixelSize: 18
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: Services.Updates.count
      color: Theme.text
    }
  }

  HoverHandler {
    id: hover
  }

  TapHandler {
    onTapped: Services.Updates.update()
  }

  Tooltip {
    target: root
    visible: hover.hovered && root.visible
    text: {
      const titles = { pacman: "Pacman", aur: "AUR", flatpak: "Flatpak" }
      const packages = Services.Updates.packages
      const lines = []
      let source = ""

      for (const pkg of packages.slice(0, root.maxListed)) {
        if (pkg.source !== source) {
          if (source) lines.push("")
          source = pkg.source
          lines.push(titles[source])
        }
        lines.push("  " + pkg.name + "  " + pkg.version)
      }

      if (packages.length > root.maxListed) {
        lines.push("", "and " + (packages.length - root.maxListed) + " more")
      }
      return lines.join("\n")
    }
  }
}
