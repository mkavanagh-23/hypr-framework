import QtQuick
import Quickshell.Io

Item {
  id: root

  // Backlight device under /sys/class/backlight
  property string device: "intel_backlight"

  property int maxBrightness: 0
  property int brightness: 0
  readonly property int percent: maxBrightness > 0 ? Math.round(brightness / maxBrightness * 100) : 0

  // Scroll distance not yet applied, so touchpads change the brightness smoothly
  property real pendingScroll: 0

  // Icons for 10%, 20%, ... 90%
  readonly property var levelIcons: [
    "\u{F1A4E}", "\u{F1A4F}", "\u{F1A50}", "\u{F1A51}", "\u{F1A52}",
    "\u{F1A53}", "\u{F1A54}", "\u{F1A55}", "\u{F1A56}"
  ]

  visible: maxBrightness > 0
  implicitWidth: brightnessIcon.implicitWidth
  implicitHeight: brightnessIcon.implicitHeight

  FileView {
    id: maxFile
    path: "/sys/class/backlight/" + root.device + "/max_brightness"
    onLoaded: root.maxBrightness = parseInt(text()) || 0
  }

  FileView {
    id: brightnessFile
    path: "/sys/class/backlight/" + root.device + "/brightness"
    onLoaded: root.brightness = parseInt(text()) || 0
  }

  // sysfs doesn't send change notifications, so poll to catch the brightness keys
  Timer {
    interval: 1000
    running: true
    repeat: true
    onTriggered: brightnessFile.reload()
  }

  Process {
    id: setProc
    onExited: brightnessFile.reload()
  }

  Text {
    id: brightnessIcon

    text: {
      if (root.percent >= 100) return "\u{F06E8}"
      const step = Math.floor(root.percent / 10)
      if (step < 1) return "\u{F0336}"
      return root.levelIcons[step - 1]
    }

    color: "#cdd6f4"
    font.pixelSize: 18
  }

  HoverHandler {
    id: hover
  }

  // 5% per notch, never fully off, to match the brightness keys
  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

    onWheel: event => {
      if (root.maxBrightness <= 0) return

      // Undo the touchpad's natural scrolling, so swiping up always turns it up.
      // Touchpads scroll in phases with pixel deltas; mouse wheels have neither
      const touchpad = event.phase !== Qt.NoScrollPhase || event.pixelDelta.y !== 0
      console.info("scroll debug:", "device", event.device.name, event.device.type, "phase", event.phase,
        "pixel", event.pixelDelta.y, "angle", event.angleDelta.y, "inverted", event.inverted, "touchpad", touchpad)
      root.pendingScroll += touchpad ? -event.angleDelta.y : event.angleDelta.y
      const steps = Math.trunc(root.pendingScroll / 120)
      if (steps === 0) return

      root.pendingScroll -= steps * 120

      // Update the icon right away instead of waiting for brightnessctl
      const step = Math.round(root.maxBrightness * 0.05)
      root.brightness = Math.max(1, Math.min(root.maxBrightness, root.brightness + steps * step))

      setProc.running = false
      setProc.command = ["brightnessctl", "-d", root.device, "set", String(root.brightness)]
      setProc.running = true
    }
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: root.percent + "%"
  }
}
