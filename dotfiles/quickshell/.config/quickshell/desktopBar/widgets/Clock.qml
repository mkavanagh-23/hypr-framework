import Quickshell
import QtQuick

Item {
  id: root

  // Click to switch between the time and the date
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
    color: "#cdd6f4"
  }

  TapHandler {
    onTapped: root.showDate = !root.showDate
  }
}

