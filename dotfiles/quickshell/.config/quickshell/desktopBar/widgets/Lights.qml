import QtQuick
import qs.services as Services
import qs.theme

// Bedroom lights. Click to turn both off if either one is on, otherwise both on
Item {
  id: root

  visible: Services.Lights.available
  implicitWidth: lightsIcon.implicitWidth
  implicitHeight: lightsIcon.implicitHeight

  Text {
    id: lightsIcon

    // nf-md-lightbulb_on, nf-md-lightbulb_question and nf-md-lightbulb_off_outline
    text: {
      if (Services.Lights.on) return "\u{F06E8}"
      return Services.Lights.known ? "\u{F0E50}" : "\u{F19E3}"
    }

    color: Services.Lights.on ? Theme.yellow : Theme.dim
    font.pixelSize: 18
  }

  HoverHandler {
    id: hover
  }

  TapHandler {
    onTapped: Services.Lights.toggle()
  }

  Tooltip {
    target: root
    visible: hover.hovered && root.visible
    text: "Bedroom Lights\nLeft: " + Services.Lights.left + "\nRight: " + Services.Lights.right
  }
}
