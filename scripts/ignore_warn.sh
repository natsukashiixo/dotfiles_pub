#!/usr/bin/env bash
#fuckin clanker always being like "there are several issues with your script"
#have it your way then, i know you scriptmog me
set -euo pipefail

ignorelist=/etc/pacman.d/ignorelist

# Ask pacman what it actually ignores, instead of grepping the file
mapfile -t ignored < <(pacman-conf IgnorePkg)
(( ${#ignored[@]} )) || exit 0

echo "Packages held back: ${ignored[*]}"
if [[ -r $ignorelist ]]; then
  sed -nE 's/^#[[:space:]]*reason:?[[:space:]]*/Reason: /Ip' "$ignorelist"
fi
