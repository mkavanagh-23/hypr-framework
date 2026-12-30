#!/bin/bash
# Write a CSS file into Cider's visual.customCSS (spa-config.yml), and make Cider
# follow the desktop's light or dark setting.
# Usage: cider-apply-css.sh [css-file]
# Safe to re-run: replaces whatever customCSS is currently set.

# Cider 4.1+ uses ~/.config/cider (older builds used ~/.config/sh.cider.genten)
CIDER_DIR="$HOME/.config/cider"
CONFIG="$CIDER_DIR/spa-config.yml"
CSS="${1:-$CIDER_DIR/themes/topbar-glass.css}"

if pgrep -f '/usr/lib/cider/' >/dev/null; then
    echo "Cider is running. Quit it fully (including tray) first, or it may overwrite the config." >&2
    exit 1
fi
[[ -f "$CONFIG" ]] || { echo "No config at $CONFIG (launch Cider once first)" >&2; exit 1; }
[[ -f "$CSS" ]] || { echo "No CSS file at $CSS" >&2; exit 1; }

cp "$CONFIG" "$CONFIG.bak"

python3 - "$CONFIG" "$CSS" <<'EOF'
import sys

config_path, css_path = sys.argv[1], sys.argv[2]
lines = open(config_path).read().split("\n")
css = open(css_path).read().rstrip("\n").split("\n")

# Locate the top-level "visual:" section, then its two-space "customCSS:" key
try:
    start = lines.index("visual:")
except ValueError:
    sys.exit("No 'visual:' section in config")

key = None
for i in range(start + 1, len(lines)):
    line = lines[i]
    if line and not line.startswith(" "):
        break  # left the visual section
    if line.startswith("  customCSS:"):
        key = i
        break
if key is None:
    sys.exit("No 'visual.customCSS' key in config")

# Find the end of the current value (block scalar lines are indented 4+ or blank)
end = key + 1
while end < len(lines) and (lines[end] == "" or lines[end].startswith("    ")):
    end += 1
# Don't swallow trailing blank lines that belong after the block
while end > key + 1 and lines[end - 1] == "":
    end -= 1

block = ["  customCSS: |"] + [("    " + l) if l else "" for l in css]
lines[key:end] = block

# "auto" follows the desktop, so the CSS can style both modes
for i in range(start + 1, len(lines)):
    if lines[i] and not lines[i].startswith(" "):
        break
    if lines[i].startswith("  appearance:"):
        lines[i] = "  appearance: auto"
        break
if "  appearance: auto" not in lines[start:]:
    sys.exit("No 'visual.appearance' key in config")
open(config_path, "w").write("\n".join(lines))
EOF

status=$?
if (( status == 0 )); then
    echo "Applied $CSS to Cider (backup: $CONFIG.bak)"
else
    mv "$CONFIG.bak" "$CONFIG"
    echo "Failed; config restored from backup" >&2
fi
exit $status
