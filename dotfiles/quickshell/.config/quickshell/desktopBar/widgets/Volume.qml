import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme

Item {
  id: root

  readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
  readonly property bool muted: audio?.muted ?? false
  readonly property int percent: Math.round((audio?.volume ?? 0) * 100)

  // Scroll distance not yet applied, so touchpads change the volume smoothly
  property real pendingScroll: 0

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

  // 3% per notch, up to 100%, to match the media keys
  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

    onWheel: event => {
      if (!root.audio) return

      // Undo the touchpad's natural scrolling, so swiping up always turns it up.
      // Only touchpads scroll in phases. The device type can't be used, as the mouse also reports as a touchpad
      const touchpad = event.phase !== Qt.NoScrollPhase
      root.pendingScroll += touchpad ? -event.angleDelta.y : event.angleDelta.y
      const steps = Math.trunc(root.pendingScroll / 120)
      if (steps === 0) return

      root.pendingScroll -= steps * 120
      root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + steps * 0.03))
    }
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
