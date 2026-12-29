import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

Item {
  id: root

  // Keeps the last known weather on screen if a later update fails
  property bool loaded: false
  property int temperature: 0
  property int weatherCode: 0
  property bool isDay: true
  property real latitude: 0
  property real longitude: 0

  readonly property var condition: describe(weatherCode, isDay)

  // Icon and text color for the temperature in °F
  readonly property color temperatureColor: {
    if (temperature < 40) return Theme.blue
    if (temperature <= 65) return Theme.text
    if (temperature <= 85) return Theme.orange
    return Theme.red
  }

  // Icon and description for a WMO weather code, as listed on https://open-meteo.com/en/docs
  function describe(code, day) {
    switch (code) {
      case 0: return { icon: day ? "\u{F0599}" : "\u{F0594}", text: day ? "Sunny" : "Clear" }
      case 1: return { icon: day ? "\u{F0599}" : "\u{F0594}", text: day ? "Mostly sunny" : "Mostly clear" }
      case 2: return { icon: day ? "\u{F0595}" : "\u{F0F31}", text: "Partly cloudy" }
      case 3: return { icon: "\u{F0590}", text: "Overcast" }
      case 45: return { icon: "\u{F0591}", text: "Foggy" }
      case 48: return { icon: "\u{F0591}", text: "Freezing fog" }
      case 51: return { icon: "\u{F0597}", text: "Light drizzle" }
      case 53: return { icon: "\u{F0597}", text: "Drizzling" }
      case 55: return { icon: "\u{F0597}", text: "Heavy drizzle" }
      case 56:
      case 57: return { icon: "\u{F067F}", text: "Freezing drizzle" }
      case 61: return { icon: "\u{F0597}", text: "Light rain" }
      case 63: return { icon: "\u{F0597}", text: "Raining" }
      case 65: return { icon: "\u{F0596}", text: "Heavy rain" }
      case 66:
      case 67: return { icon: "\u{F067F}", text: "Freezing rain" }
      case 71: return { icon: "\u{F0598}", text: "Light snow" }
      case 73: return { icon: "\u{F0598}", text: "Snowing" }
      case 75: return { icon: "\u{F0F36}", text: "Heavy snow" }
      case 77: return { icon: "\u{F0598}", text: "Snow grains" }
      case 80: return { icon: "\u{F0597}", text: "Light rain showers" }
      case 81: return { icon: "\u{F0597}", text: "Rain showers" }
      case 82: return { icon: "\u{F0596}", text: "Heavy rain showers" }
      case 85: return { icon: "\u{F0598}", text: "Snow showers" }
      case 86: return { icon: "\u{F0F36}", text: "Heavy snow showers" }
      case 95: return { icon: "\u{F067E}", text: "Thunderstorm" }
      case 96:
      case 99: return { icon: "\u{F067E}", text: "Thunderstorm with hail" }
    }

    return { icon: "\u{F0590}", text: "Unknown conditions" }
  }

  visible: loaded
  implicitWidth: content.implicitWidth
  implicitHeight: content.implicitHeight

  // Find the approximate location from the public IP, then get the weather there
  Process {
    id: weatherProc

    command: ["sh", "-c", `
      loc=$(curl -sf --max-time 10 https://ipinfo.io/loc) || exit 1
      curl -sf --max-time 10 "https://api.open-meteo.com/v1/forecast?latitude=\${loc%,*}&longitude=\${loc#*,}&current=temperature_2m,weather_code,is_day&temperature_unit=fahrenheit"
    `]

    running: true

    stdout: StdioCollector {
      onStreamFinished: {
        let current = null
        let forecast = null
        try {
          forecast = JSON.parse(this.text)
          current = forecast.current
        } catch (e) {
          // Empty or cut off when the request failed
        }

        if (current) {
          root.temperature = Math.round(current.temperature_2m)
          root.weatherCode = current.weather_code
          root.isDay = current.is_day === 1
          root.latitude = forecast.latitude
          root.longitude = forecast.longitude
          root.loaded = true
        }

        // Every 30 minutes, or sooner after a failure, such as no network yet at login
        updateTimer.interval = (current ? 30 : 1) * 60 * 1000
        updateTimer.restart()
      }
    }
  }

  Timer {
    id: updateTimer
    onTriggered: weatherProc.running = true
  }

  Row {
    id: content

    spacing: 6

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.condition.icon
      color: root.temperatureColor
      font.pixelSize: 18
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.temperature + "°F"
      color: root.temperatureColor
    }
  }

  HoverHandler {
    id: hover
  }

  // Open the weather for the same location in the browser
  TapHandler {
    onTapped: Quickshell.execDetached([
      "xdg-open", "https://weather.com/weather/today/l/" + root.latitude.toFixed(2) + "," + root.longitude.toFixed(2)
    ])
  }

  Tooltip {
    target: root
    visible: hover.hovered
    text: root.condition.text
  }
}
