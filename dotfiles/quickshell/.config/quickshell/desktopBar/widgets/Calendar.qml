import QtQuick
import qs.theme

// The month that `date` is in, with that day highlighted
Column {
  id: root

  required property date date

  // Separate numbers, so the days are only laid out again when the day changes
  readonly property int year: date.getFullYear()
  readonly property int month: date.getMonth()
  readonly property int today: date.getDate()

  // 0 is Sunday. Follows the system's region
  readonly property int firstWeekday: Qt.locale().firstDayOfWeek % 7
  // Empty cells before the 1st
  readonly property int offset: (new Date(year, month, 1).getDay() - firstWeekday + 7) % 7
  // Day 0 of the next month is the last day of this one
  readonly property int dayCount: new Date(year, month + 1, 0).getDate()

  spacing: 6

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    text: Qt.formatDate(root.date, "MMMM yyyy")
    color: Theme.text
    font.bold: true
  }

  Grid {
    columns: 7

    Repeater {
      model: 7

      Text {
        required property int index

        width: 28
        height: 24
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: Qt.locale().dayName((root.firstWeekday + index) % 7, Locale.ShortFormat).slice(0, 2)
        color: Theme.dim
      }
    }

    Repeater {
      model: root.offset + root.dayCount

      Rectangle {
        id: cell

        required property int index

        readonly property int day: index - root.offset + 1
        readonly property bool isToday: day === root.today

        width: 28
        height: 24
        radius: 6
        color: isToday ? Theme.orange : "transparent"

        Text {
          anchors.centerIn: parent
          text: cell.day > 0 ? cell.day : ""
          color: cell.isToday ? Theme.background : Theme.text
          font.bold: cell.isToday
        }
      }
    }
  }
}
