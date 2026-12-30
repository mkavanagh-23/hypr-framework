import Quickshell
import QtQuick
import qs.theme

Item {
  id: root

  // Click to switch between the time and the date, right-click to switch the light and dark theme
  property bool showDate: false

  implicitWidth: clockText.implicitWidth
  implicitHeight: clockText.implicitHeight

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  Text {
    id: clockText

    text: root.showDate
      ? Qt.formatDateTime(clock.date, "dddd | HH:mm | d MMMM")
      : "󰣇 " + Qt.formatDateTime(clock.date, "HH:mm")
    color: Theme.text
  }

  TapHandler {
    onTapped: root.showDate = !root.showDate
  }

  TapHandler {
    acceptedButtons: Qt.RightButton
    onTapped: Theme.toggle()
  }

  HoverHandler {
    id: hover
  }

  Tooltip {
    target: root
    visible: hover.hovered
    content: Calendar {
      date: clock.date
    }
  }
}
