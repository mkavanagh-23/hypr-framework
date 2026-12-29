import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import qs.theme

// Now playing, from any MPRIS player: Cider, browser tabs (YouTube, Jellyfin), mpv, ...
Item {
  id: root

  // Players, leaving out playerctld, which only mirrors the others
  readonly property var players: Mpris.players.values.filter(p => !p.dbusName.includes("playerctld"))

  // The player last seen playing, or picked by scrolling
  property MprisPlayer chosen: null

  // Show the chosen player while it's still around, otherwise whichever is playing, otherwise any
  readonly property MprisPlayer player: {
    if (chosen && players.includes(chosen)) return chosen
    return players.find(p => p.isPlaying) ?? players[0] ?? null
  }

  readonly property string title: player?.trackTitle ?? ""
  readonly property string artist: player?.trackArtist ?? ""

  // Dim while paused
  readonly property color textColor: player?.isPlaying ? Theme.text : Theme.dim

  // Hide when nothing is playing anything
  visible: player !== null && title !== ""

  // Wide enough for the whole title. The bar makes it narrower when that doesn't fit
  implicitWidth: row.implicitWidth
  implicitHeight: row.implicitHeight

  // Follow whichever player starts playing most recently
  Instantiator {
    model: Mpris.players

    Connections {
      required property MprisPlayer modelData

      target: modelData

      function onIsPlayingChanged() {
        if (modelData.isPlaying) root.chosen = modelData
      }
    }
  }

  RowLayout {
    id: row

    width: root.width
    spacing: 8

    Text {
      // Shows the current state: play while playing, pause while paused
      text: root.player?.isPlaying ? "\u{F040A}" : "\u{F03E4}"
      color: Theme.text
      font.pixelSize: 16
    }

    // Scrolls when the text is too long to fit
    Item {
      id: marquee

      readonly property string text: root.artist ? root.title + " — " + root.artist : root.title
      // Rounded up, as layouts only give out whole pixels
      readonly property int textWidth: Math.ceil(label.implicitWidth)
      readonly property bool overflows: textWidth > width
      // Space between the end of the text and its repeat
      readonly property int gap: 48
      // Scroll speed in pixels per second
      readonly property int speed: 40

      Layout.fillWidth: true
      Layout.preferredWidth: textWidth
      implicitHeight: label.implicitHeight
      clip: true

      // Two copies, so the start comes round again right behind the end
      Row {
        id: strip

        spacing: marquee.gap

        Text {
          id: label

          text: marquee.text
          // Titles come from outside and must not be read as HTML
          textFormat: Text.PlainText
          color: root.textColor
        }

        Text {
          visible: marquee.overflows
          text: marquee.text
          textFormat: Text.PlainText
          color: root.textColor
        }
      }

      // Pause at the start, scroll one copy along, then jump back, which looks the same
      SequentialAnimation {
        id: scroll

        running: marquee.overflows && root.visible
        loops: Animation.Infinite

        PauseAnimation { duration: 2000 }

        NumberAnimation {
          target: strip
          property: "x"
          from: 0
          to: -(label.implicitWidth + marquee.gap)
          duration: (label.implicitWidth + marquee.gap) / marquee.speed * 1000
        }

        onStopped: strip.x = 0
      }

      // Start from the beginning when the track changes
      onTextChanged: {
        strip.x = 0
        if (scroll.running) scroll.restart()
      }
    }
  }

  HoverHandler {
    id: hover
  }

  // Left click plays or pauses, middle click goes back, right click skips
  TapHandler {
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

    onTapped: (point, button) => {
      const p = root.player
      if (!p) return

      if (button === Qt.LeftButton) {
        if (p.canTogglePlaying) p.togglePlaying()
      } else if (button === Qt.MiddleButton) {
        if (p.canGoPrevious) p.previous()
      } else if (p.canGoNext) {
        p.next()
      }
    }
  }

  // Scroll to switch between players when more than one is open
  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

    property real pendingScroll: 0

    onWheel: event => {
      const list = root.players
      if (list.length < 2) return

      pendingScroll += event.angleDelta.y
      const steps = Math.trunc(pendingScroll / 120)
      if (steps === 0) return

      pendingScroll -= steps * 120
      const i = Math.max(0, list.indexOf(root.player))
      root.chosen = list[((i - steps) % list.length + list.length) % list.length]
    }
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: {
      const p = root.player
      if (!p) return ""

      const lines = [root.title]
      if (root.artist) lines.push(root.artist)
      if (p.trackAlbum) lines.push(p.trackAlbum)
      lines.push("")

      let source = p.identity
      if (root.players.length > 1) {
        source += "  (" + (root.players.indexOf(p) + 1) + "/" + root.players.length + ", scroll to switch)"
      }
      lines.push(source)
      return lines.join("\n")
    }
  }
}
