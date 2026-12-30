#!/bin/bash
# Link the Betterbird theme into a profile. Safe to run again.
# Usage: setup.sh [profile-folder]     (default: the profile Betterbird opens by default)

DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# Betterbird shares Thunderbird's folder
export THEME_DIR=$DIR APP_NAME=Betterbird APP_ROOT="$HOME/.config/thunderbird"
export APP_PROCESS='betterbird|betterbird-bin|thunderbird|thunderbird-bin'
exec "$DIR/../zen/setup.sh" "$@"
