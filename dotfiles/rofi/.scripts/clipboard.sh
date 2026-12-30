#!/bin/bash
# Clipboard history, stored by cliphist and shown with rofi
#
#   clipboard.sh         Show the history
#   clipboard.sh watch   Record what is copied. Started by Hyprland
#   clipboard.sh wipe    Forget everything

# Only in memory, as copied passwords can end up in it. It's gone after a restart
dir="${XDG_RUNTIME_DIR:?}/clipboard"
mkdir -p -m 700 "$dir/images"

history() {
  cliphist -db-path "$dir/db" -max-items 200 "$@"
}

wipe() {
  rm -rf "$dir/db" "${dir:?}/images"
}

# Runs for every copy, with the content as input. Apps can offer both text and an image. An office
# app does so for plain text, and a browser for an image. Only one of them is stored
store() {
  # A password manager can mark what it copies. Closing an app also empties the clipboard, but
  # what it had copied should stay in the history
  [[ $CLIPBOARD_STATE == sensitive || $CLIPBOARD_STATE == nil ]] && return

  local file types
  types=$(wl-paste --list-types 2>/dev/null)
  if [[ $1 == image ]]; then
    [[ $CLIPBOARD_STATE == data ]] && ! grep -q '^text/plain' <<<"$types" && history store
    return
  fi

  file=$(mktemp -p "$dir")
  cat >"$file"
  if [[ $CLIPBOARD_STATE == clear || -z $(tr -d '\0' <"$file" | head -c 1) ]]; then
    # Password managers without the mark, such as browser extensions, clear the clipboard after a
    # while. Forget the password too
    history list | head -n 1 | history delete
  elif grep -q '^text/plain' <<<"$types" || ! grep -q '^image/' <<<"$types"; then
    history store <"$file"
  fi
  rm -f "$file"
}

watch() {
  exec 9>"$dir/lock"
  flock -n 9 || exit 0
  wl-paste --type text --watch "$0" store text &
  wl-paste --type image --watch "$0" store image &
  wait
}

# Prints the entries for rofi, with small versions of images as icons
entries() {
  local line id text
  for line in "$@"; do
    id=${line%%$'\t'*} text=${line#*$'\t'}
    if [[ $text =~ ^\[\[\ binary\ data\ (.*)\ (png|jpg|jpeg|gif|bmp|webp)\ ([0-9]+x[0-9]+)\ \]\]$ ]]; then
      [[ -s $dir/images/$id ]] || history decode "$id" >"$dir/images/$id"
      printf 'Image, %s, %s\0icon\x1f%s\n' "${BASH_REMATCH[3]}" "${BASH_REMATCH[1]}" "$dir/images/$id"
    else
      printf '%s\n' "$text"
    fi
  done
}

menu() {
  local -a lines
  local index=0 status
  while true; do
    mkdir -p "$dir/images"
    mapfile -t lines < <(history list 2>/dev/null)
    if ((${#lines[@]} == 0)); then
      rofi -theme oldworld-green -e "Nothing copied yet"
      return
    fi

    index=$(entries "${lines[@]}" | rofi -dmenu -i -p "Clipboard" -theme oldworld-green \
      -format i -no-custom -show-icons -selected-row "$index" \
      -theme-str 'window { width: 640; } element-icon { size: 1.6em; } element-text { vertical-align: 0.5; }' \
      -mesg "Enter: copy    Alt+D: delete    Alt+W: delete all" \
      -kb-custom-1 "Alt+d" -kb-custom-2 "Alt+w")
    status=$?
    case $status in
      0)
        # wl-copy recognizes images by itself, but not very short text
        local -a type=()
        [[ ${lines[index]#*$'\t'} == '[[ binary data '* ]] || type=(--type text/plain)
        history decode "${lines[index]%%$'\t'*}" | wl-copy "${type[@]}"
        return
        ;;
      10)
        history delete <<<"${lines[index]}"
        rm -f "$dir/images/${lines[index]%%$'\t'*}"
        ;;
      11) wipe; return ;;
      *) return ;;
    esac
  done
}

case ${1:-menu} in
  menu | watch | wipe) "${1:-menu}" ;;
  store) store "$2" ;;
  *) echo "usage: clipboard.sh [watch|wipe]" >&2; exit 1 ;;
esac
