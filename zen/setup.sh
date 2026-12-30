#!/bin/bash
# Link the Zen Browser theme into a profile. Safe to run again.
# Usage: setup.sh [profile-folder]     (default: the profile Zen opens by default)
# ../betterbird/setup.sh runs this with its own values for the lines below

DIR=${THEME_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}
NAME=${APP_NAME:-Zen}
ROOT=${APP_ROOT:-$HOME/.config/zen}
PROCESS=${APP_PROCESS:-zen|zen-bin}

if pgrep -x "$PROCESS" >/dev/null; then
    echo "$NAME is running. Close it first." >&2
    exit 1
fi

profile=${1:-}
if [[ -z $profile ]]; then
    # [Install...] sections name the profile in use. A path is relative to the app's folder
    profile=$(awk -F= '/^\[/ { install = /^\[Install/ } install && $1 == "Default" { print $2; exit }' \
        "$ROOT/profiles.ini" 2>/dev/null)
    [[ -n $profile && $profile != /* ]] && profile="$ROOT/$profile"
fi
[[ -n $profile && -d $profile ]] || { echo "No $NAME profile found. Open $NAME once first." >&2; exit 1; }

link() {
    local target=$profile/$2
    if [[ -e $target && ! $target -ef $1 ]]; then
        [[ -e $target.bak ]] && { echo "$target and $target.bak both exist, move one away first" >&2; return 1; }
        mv "$target" "$target.bak" && echo "Kept your old $2 as $2.bak"
    fi
    ln -sfn "$1" "$target"
}

mkdir -p "$profile/chrome"
link "$DIR/userChrome.css" chrome/userChrome.css && link "$DIR/user.js" user.js || exit 1
if [[ -f $DIR/userContent.css ]]; then
    link "$DIR/userContent.css" chrome/userContent.css || exit 1
fi
echo "Linked the theme into $profile"
