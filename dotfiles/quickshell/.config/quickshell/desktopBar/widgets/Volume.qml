import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme

Item {
  id: root

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var audio: sink?.audio ?? null
  readonly property bool muted: audio?.muted ?? false
  readonly property int percent: Math.round((audio?.volume ?? 0) * 100)

  implicitWidth: volumeIcon.implicitWidth
  implicitHeight: volumeIcon.implicitHeight

  Text {
    id: volumeIcon

    text: {
      if (root.muted) return "\u{F075F}"
      if (root.percent >= 67) return "\u{F057E}"
      if (root.percent >= 34) return "\u{F0580}"
      if (root.percent >= 1) return "\u{F057F}"
      return "\u{F0581}"
    }

    color: root.muted ? Theme.dim : Theme.text
    font.pixelSize: 18
  }

  HoverHandler {
    id: hover
  }

  TapHandler {
    onTapped: {
      if (root.audio) root.audio.muted = !root.audio.muted
    }
  }

  VolumeScroll {
    audio: root.audio
  }

  TapHandler {
    acceptedButtons: Qt.RightButton
    onTapped: Quickshell.execDetached(["pavucontrol"])
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: {
      if (!root.sink) return "No output device"

      const volume = "Volume " + root.percent + "%" + (root.muted ? " (muted)" : "")
      return volume + "\n" + (root.sink.description || root.sink.name)
    }
  }

  PwObjectTracker {
    objects: [root.sink]
  }
}
