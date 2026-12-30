import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme

Item {
  id: root

  readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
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
    text: root.percent + "%" + (root.muted ? " (muted)" : "")
  }

  PwObjectTracker {
    objects: [Pipewire.defaultAudioSink]
  }
}
