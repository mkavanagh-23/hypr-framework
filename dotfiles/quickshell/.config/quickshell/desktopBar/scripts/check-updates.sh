#!/usr/bin/env bash
# Lists the available updates as "source<TAB>package<TAB>version".
# A source that couldn't be checked gives "source<TAB>" instead.

# Wait for any other check, such as one from before the bar reloaded.
# checkupdates fails when run twice at once, as both use the same temporary database
exec {lock}>"${XDG_RUNTIME_DIR:-/tmp}/quickshell-check-updates.lock"
flock -w 60 "$lock"

check_pacman() {
  local out rc
  out=$(checkupdates --nocolor 2>/dev/null)
  rc=$?

  # 2 means no updates
  if ((rc != 0 && rc != 2)); then
    printf 'pacman\t\n'
    return
  fi

  awk 'NF { name = $1; $1 = ""; print "pacman\t" name "\t" substr($0, 2) }' <<<"$out"
}

check_aur() {
  local out rc errors
  errors=$(mktemp) || { printf 'aur\t\n'; return; }
  out=$(paru -Qua --color never 2>"$errors" </dev/null)
  rc=$?

  # Also exits with 1 when there are no updates, but then without an error
  if ((rc != 0)) && [[ -s $errors ]]; then
    printf 'aur\t\n'
  else
    # Packages in IgnorePkg are listed too, but won't be updated
    awk 'NF && !/\[ignored\]/ { name = $1; $1 = ""; print "aur\t" name "\t" substr($0, 2) }' <<<"$out"
  fi

  rm -f "$errors"
}

check_flatpak() {
  local out
  if ! out=$(flatpak remote-ls --updates --columns=application,branch 2>/dev/null); then
    printf 'flatpak\t\n'
    return
  fi

  # Many runtimes have no version, so show the branch
  awk -F '\t' 'NF { print "flatpak\t" $1 "\t" $2 }' <<<"$out" | sort -u
}

# Check at the same time, but keep the output in order
exec {pacman}< <(check_pacman) {aur}< <(check_aur) {flatpak}< <(check_flatpak)
cat <&"$pacman"
cat <&"$aur"
cat <&"$flatpak"
