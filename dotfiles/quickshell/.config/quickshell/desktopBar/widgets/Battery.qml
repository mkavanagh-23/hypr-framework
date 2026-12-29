import QtQuick
import Quickshell.Services.UPower
import qs.theme

Item {
  id: root

  readonly property var device: UPower.displayDevice
  readonly property int percent: Math.round(device.percentage * 100)

  // Charge limit set in the BIOS, which Linux can't see. The widget treats this as full
  readonly property int chargeLimit: 85
  readonly property int level: Math.min(100, Math.round(percent / chargeLimit * 100))

  readonly property bool charging: device.state === UPowerDeviceState.Charging
    || device.state === UPowerDeviceState.PendingCharge
    || device.state === UPowerDeviceState.FullyCharged
  readonly property bool low: percent <= 10 && !charging

  readonly property color levelColor: {
    if (level <= 20) return Theme.red
    if (level <= 40) return Theme.orange
    if (level <= 60) return Theme.yellow
    return Theme.green
  }

  // Icons for 10%, 20%, ... 100%
  readonly property var dischargingIcons: [
    "\u{F007A}", "\u{F007B}", "\u{F007C}", "\u{F007D}", "\u{F007E}",
    "\u{F007F}", "\u{F0080}", "\u{F0081}", "\u{F0082}", "\u{F0079}"
  ]
  readonly property var chargingIcons: [
    "\u{F089C}", "\u{F0086}", "\u{F0087}", "\u{F0088}", "\u{F089D}",
    "\u{F0089}", "\u{F089E}", "\u{F008A}", "\u{F008B}", "\u{F0085}"
  ]

  visible: device.isLaptopBattery
  implicitWidth: batteryIcon.implicitWidth
  implicitHeight: batteryIcon.implicitHeight

  Text {
    id: batteryIcon

    text: {
      if (root.low) return "\u{F0083}"

      const icons = root.charging ? root.chargingIcons : root.dischargingIcons
      const step = Math.max(1, Math.min(10, Math.round(root.level / 10)))
      return icons[step - 1]
    }

    color: root.levelColor
    font.pixelSize: 18
  }

  HoverHandler {
    id: hover
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: root.level + "% (" + root.percent + "%)" + (root.charging ? ", charging" : "")
  }
}
