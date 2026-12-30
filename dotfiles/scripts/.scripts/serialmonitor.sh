#!/bin/bash

# First menu: Select device from /dev starting with ttyACM or ttyUSB (case-insensitive)
devices=$(ls /dev | grep -E -i '^tty(ACM|USB)' | sort)
if [[ -z "$devices" ]]; then
    notify-send "󱎔 Serial Monitor" "No serial devices are connected"
    exit 1
fi
device=$(rofi -dmenu -p "Serial Device:" -theme oldworld-green <<<"$devices")
[[ -z "$device" ]] && exit 1  # Exit if nothing selected

# Second menu: Select baud rate (edit this list as needed)
baudrate=$(printf "9600\n19200\n38400\n57600\n115200\n230400\n" | rofi -dmenu -p "Serial Baudrate:" -theme oldworld-green)
[[ -z "$baudrate" ]] && exit 1  # Exit if nothing selected

notify-send "󱎔 Serial Monitor" "Monitoring device on '/dev/$device' ($baudrate baud)"

# Launch screen with selected device and baud rate
# The delay lets the window reach its final size before screen draws
session="serialmonitor-$$"
ghostty --title="Serial Monitor" -e sh -c 'sleep 0.2; exec screen -S "$1" "$2" "$3"' sh "$session" "/dev/$device" "$baudrate"

# Closing the window only detaches screen, which would keep the device busy
screen -S "$session" -X quit >/dev/null
