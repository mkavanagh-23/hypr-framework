#!/usr/bin/env bash
# Backup of the GRUB, Plymouth and console setup. Run with sudo, as /efi is only readable by root
#
#   boot-theme.sh check     Compare this backup with the system. Changes nothing
#   boot-theme.sh restore   Copy the backup to the system. Replaced files are kept in
#                           /var/backups/boot-theme-<time>
#
# Neither rebuilds or signs any boot files, see README.md for that
set -euo pipefail

SYSTEM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PENGUIN="$SYSTEM_DIR/../third_party/framework-penguin"
PLYMOUTH_THEME="/usr/share/plymouth/themes/framework-penguin"
GRUB_THEME="/efi/grub/themes/turtle"

die() {
    echo "Error: $*" >&2
    exit 1
}

# Puts together everything as it should be on this computer
build() {
    local uuid
    # Mounts it, where that only happens on first use
    ls /efi >/dev/null 2>&1 || true
    uuid=$(findmnt -t vfat -no UUID /efi | head -n 1) || true
    [[ -n $uuid ]] || die "no EFI partition is mounted on /efi"
    [[ -f $PENGUIN/framework-penguin.script ]] ||
        die "run this first: git submodule update --init third_party/framework-penguin"

    cp -r "$SYSTEM_DIR/files/." "$STAGE"
    # The ID of the EFI partition isn't in the repo, as the repo is public
    sed -i "s/@ESP_UUID@/$uuid/g" "$STAGE/etc/grub.d/40_custom"

    mkdir -p "$STAGE$PLYMOUTH_THEME" "$STAGE$GRUB_THEME"
    cp -r "$PENGUIN/." "$STAGE$PLYMOUTH_THEME"
    rm -rf "$STAGE$PLYMOUTH_THEME/.git"
    cp "$SYSTEM_DIR"/plymouth-images/*.png "$STAGE$PLYMOUTH_THEME"
    cp -r "$SYSTEM_DIR/grub-theme/turtle/." "$STAGE$GRUB_THEME"
}

check() {
    local file different=0
    while IFS= read -r -d '' file; do
        if [[ ! -e $file ]]; then
            echo "missing:   $file"
        elif ! cmp -s "$STAGE$file" "$file"; then
            echo "different: $file"
        else
            continue
        fi
        different=1
    done < <(cd "$STAGE" && find . -type f -printf '/%P\0' | sort -z)
    ((different)) && return 1
    echo "The system matches the backup"
}

restore() {
    local file mode backup
    backup="/var/backups/boot-theme-$(date +%Y%m%d-%H%M%S)"
    while IFS= read -r -d '' file; do
        cmp -s "$STAGE$file" "$file" && continue
        if [[ -e $file ]]; then
            mkdir -p "$backup$(dirname "$file")"
            cp -p "$file" "$backup$file"
        fi
        mode=644
        [[ $file == /etc/grub.d/* || $file == /usr/local/sbin/* ]] && mode=755
        install -D -m "$mode" "$STAGE$file" "$file"
        echo "restored:  $file"
    done < <(cd "$STAGE" && find . -type f -printf '/%P\0' | sort -z)
    [[ ! -d $backup ]] || echo "The replaced files are in $backup"
    echo "Boot files were not rebuilt. See system/README.md for the next steps"
}

[[ ${1:-} == check || ${1:-} == restore ]] || die "usage: boot-theme.sh check|restore"
((EUID == 0)) || die "run this with sudo"

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
build
"$1"
