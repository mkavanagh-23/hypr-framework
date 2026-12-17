import QtQuick
import Quickshell.Services.Pipewire

Item {
  id: root

  readonly property var audio: Pipewire.defaultAudioSource?.audio ?? null
  readonly property bool muted: audio?.muted ?? false

  visible: Pipewire.defaultAudioSource !== null
  implicitWidth: micIcon.implicitWidth
  implicitHeight: micIcon.implicitHeight

  Text {
    id: micIcon

    text: root.muted ? "\u{F036D}" : "\u{F036C}"
    color: "#cdd6f4"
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

  Tooltip {
    target: root
    visible: hover.hovered
    text: root.muted ? "Microphone muted" : "Microphone on"
  }

  PwObjectTracker {
    objects: [Pipewire.defaultAudioSource]
  }
}
