import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme

Item {
  id: root

  readonly property var source: Pipewire.defaultAudioSource
  readonly property var audio: source?.audio ?? null
  readonly property bool muted: audio?.muted ?? false
  readonly property int percent: Math.round((audio?.volume ?? 0) * 100)

  visible: source !== null
  implicitWidth: micIcon.implicitWidth
  implicitHeight: micIcon.implicitHeight

  Text {
    id: micIcon

    text: root.muted ? "\u{F036D}" : "\u{F036C}"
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
      if (!root.source) return "No input device"

      const volume = "Microphone " + root.percent + "%" + (root.muted ? " (muted)" : "")
      return volume + "\n" + (root.source.description || root.source.name)
    }
  }

  PwObjectTracker {
    objects: [root.source]
  }
}
