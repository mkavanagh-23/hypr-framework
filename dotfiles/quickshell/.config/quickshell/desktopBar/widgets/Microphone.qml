import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme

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

  TapHandler {
    acceptedButtons: Qt.RightButton
    onTapped: Quickshell.execDetached(["pavucontrol"])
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
