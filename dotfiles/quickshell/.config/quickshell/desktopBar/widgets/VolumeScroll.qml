import QtQuick

// Scroll to change the volume of `audio`, 3% per notch, up to 100%, to match the media keys
WheelHandler {
  // Of a Pipewire node, null when there is none
  required property var audio

  // Scroll distance not yet applied, so touchpads change the volume smoothly
  property real pendingScroll: 0

  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

  onWheel: event => {
    if (!audio) return

    // Undo the touchpad's natural scrolling, so swiping up always turns it up.
    // Only touchpads scroll in phases. The device type can't be used, as the mouse also reports as a touchpad
    const touchpad = event.phase !== Qt.NoScrollPhase
    pendingScroll += touchpad ? -event.angleDelta.y : event.angleDelta.y
    const steps = Math.trunc(pendingScroll / 120)
    if (steps === 0) return

    pendingScroll -= steps * 120
    audio.volume = Math.max(0, Math.min(1, audio.volume + steps * 0.03))
  }
}
