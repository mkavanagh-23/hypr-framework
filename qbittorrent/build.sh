#!/bin/bash
# Build qBittorrent's WebUI with the OldWorld theme, as a folder for its "alternative WebUI"
# setting. Needs curl and tar. Safe to run again.
# Usage: build.sh [version] [folder]     (default: 5.2.2, and webui/ next to this script)
#
# The version has to be the one qBittorrent runs, so build again after updating it.

set -euo pipefail

DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
VERSION=${1:-5.2.2}
OUT=${2:-$DIR/webui}

# Only ever replace a folder that looks like a WebUI
if [[ -e $OUT && ! -f $OUT/private/index.html && -n $(ls -A "$OUT" 2>/dev/null || echo file) ]]; then
    echo "$OUT exists and isn't a WebUI. Choose another folder." >&2
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Downloading qBittorrent $VERSION"
curl -fsSL -o "$tmp/source.tar.gz" \
    "https://github.com/qbittorrent/qBittorrent/archive/refs/tags/release-$VERSION.tar.gz"
tar -xzf "$tmp/source.tar.gz" -C "$tmp" --strip-components=3 \
    "qBittorrent-release-$VERSION/src/webui/www"
www=$tmp/www

# Replace text in a file, and say so if an update of qBittorrent removed it
replace() {
    local file=$1 pattern=$2 text=$3
    if grep -q -- "$pattern" "$www/$file"; then
        sed -i "s|$pattern|$text|g" "$www/$file"
    else
        echo "Warning: '$pattern' is gone from $file, so a part of it isn't themed" >&2
    fi
}

# Theme. The login page can only load files from public/
cp "$DIR/oldworld.css" "$www/public/css/"
cp "$DIR/oldworld.css" "$www/private/css/"
link='<link rel="stylesheet" type="text/css" href="css/oldworld.css?v=${CACHEID}">'
# qBittorrent only sends this policy with its built-in WebUI, so the pages bring it themselves
policy="default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; script-src 'self' 'unsafe-inline'; object-src 'none'; form-action 'self'; frame-src 'self' blob:;"
for page in "$www"/public/index.html "$www"/private/*.html; do
    sed -i -e "s|<meta charset=\"UTF-8\">|&\n    <meta http-equiv=\"Content-Security-Policy\" content=\"$policy\">|" \
        -e "s|^</head>|    $link\n</head>|" "$page"
    grep -q 'oldworld.css' "$page" && grep -q 'Content-Security-Policy' "$page" ||
        echo "Warning: ${page##*/} isn't themed" >&2
done

# Articles in the RSS tab are shown in a frame, which loads its own styles
replace private/views/rss.html 'css/style.css?v=${CACHEID}"></head>' \
    "css/style.css?v=\${CACHEID}\">$link</head>"

# The bars on the General tab are drawn on a canvas, so they take their colors from the CSS
bars=private/scripts/piecesbar.js
replace $bars 'this\._styles\.haveColor' 'getComputedStyle(this).accentColor'
replace $bars 'this\._styles\.downloadingColor' 'getComputedStyle(this).caretColor'
replace $bars '`hsl(${hue}, ${saturation}%, ${lightness}%)`' \
    'getComputedStyle(this).accentColor; this._ctx.globalAlpha = 0.15 + (0.85 * normalizedValue)'

# Icons: old color, dark mode, light mode. An image follows the mode of the page it's on
colors=(
    '#1e90ff #92a2d5 #3c539d'
    '#4169e1 #92a2d5 #3c539d'
    '#6495ed #92a2d5 #3c539d'
    '#f00    #ea83a5 #973254'
    '#ff8c00 #f5a191 #8f3f30'
    '#cd853f #e6b99d #7e4a2a'
    '#32cd32 #90b99f #3c5f48'
    '#008000 #90b99f #3c5f48'
    '#3cb371 #90b99f #3c5f48'
    '#008080 #85b5ba #375d61'
    '#8250df #aca1cf #5c4b94'
    '#808080 #9f9ca6 #56525e'
    'gray    #9f9ca6 #56525e'
    '#999    #6c6874 #6c6874'
    '#c4c4c4 #3b3b3e #c4c0cb'
    '#fff    #3b3b3e #c4c0cb'
)
edits=()
light=
for entry in "${colors[@]}"; do
    read -r old dark new <<<"$entry"
    edits+=(-e "s/\(fill\|stroke\)=\"$old\"/\1=\"$dark\"/g")
    [[ $light == *"\"$dark\""* ]] ||
        light+="[fill=\"$dark\"]{fill:$new}[stroke=\"$dark\"]{stroke:$new}"
done
style="<style>@media (prefers-color-scheme: light){$light}</style>"
for icon in "$www"/private/images/*.svg; do
    [[ ${icon##*/} == qbittorrent* ]] && continue
    sed -i "${edits[@]}" -e "0,/<svg[^>]*>/s|<svg[^>]*>|&$style|" "$icon"
done

# Not part of the WebUI. The translations are sources, which qBittorrent can't read, so the
# page is in English
rm -rf "$www"/{test,translations} "$www"/{*.py,*.mjs,*.json,*.qrc,*.md} "$www"/.[!.]*
# qBittorrent may run as another user
chmod -R u=rwX,go=rX "$www"

rm -rf "$OUT"
mkdir -p "$(dirname "$OUT")"
cp -r "$www" "$OUT"
echo "Built $OUT"
