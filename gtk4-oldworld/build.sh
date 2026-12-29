#!/bin/bash
# Builds the GTK4 theme from the Kanagawa submodule with the colors in palette.scss
# and the see-through background in transparency.css

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_DIR/third_party/kanagawa/themes/src"
DEST_DIR="$REPO_DIR/dotfiles/gtk/.config/gtk-4.0"

command -v sassc >/dev/null || { echo "sassc is required: pacman -S sassc" >&2; exit 1; }
[ -d "$SRC_DIR" ] || { echo "Missing submodule, run: git submodule update --init" >&2; exit 1; }

# Build in a temporary copy, so the submodule stays unmodified
BUILD_DIR="$(mktemp -d)"
trap 'rm -rf "$BUILD_DIR"' EXIT
mkdir "$BUILD_DIR/main"
cp -r "$SRC_DIR/sass" "$BUILD_DIR/sass"
cp -r "$SRC_DIR/main/gtk-4.0" "$BUILD_DIR/main/gtk-4.0"

cp "$REPO_DIR/gtk4-oldworld/palette.scss" "$BUILD_DIR/sass/_color-palette-default.scss"
sed '/\$theme:/s/default/orange/' "$SRC_DIR/sass/_tweaks.scss" > "$BUILD_DIR/sass/_tweaks-temp.scss"

sassc -t expanded "$BUILD_DIR/main/gtk-4.0/gtk-Dark.scss" "$BUILD_DIR/gtk.css"
cat "$BUILD_DIR/gtk.css" "$REPO_DIR/gtk4-oldworld/transparency.css" > "$DEST_DIR/gtk.css"
echo "Built $DEST_DIR/gtk.css"
