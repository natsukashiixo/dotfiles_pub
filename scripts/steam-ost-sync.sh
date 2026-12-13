#!/usr/bin/env bash
set -euo pipefail

# One-way copy of Steam soundtracks to the NAS music library, in the library's layout:
#   <steam library>/steamapps/music/<Album>/flac/*  ->  $DEST/<Album>/*   (flat, FLAC only)
# Albums without a flac/ folder are copied as they are. Loose files next to the format
# folders (covers, booklets) come along. Only files missing on the NAS are copied: a file
# that is already there is never overwritten (you may have tagged it or embedded a cover),
# and nothing is ever deleted on either side.
#
#   steam-ost-sync.sh       copy what's missing on the NAS
#   steam-ost-sync.sh -n    dry run: list what would be copied
#
# Albums are matched by Steam's folder name: an album copied by hand under another name
# gets a second copy, so rename the NAS folder to Steam's name first.

DEST="${STEAM_OST_DEST:-/mnt/ntsuNAS/Music/Video Game Music}"
STEAM="${STEAM_ROOT:-$HOME/.local/share/Steam}"

dry=()
case "${1:-}" in
  -n|--dry-run) dry=(-n -v) ;;
  "") ;;
  *) echo "usage: ${0##*/} [-n]" >&2; exit 2 ;;
esac

log() { printf '%s %s\n' "$(date '+%F %T')" "$*"; }

# Touching the folder triggers the CIFS automount; no NAS, no sync.
if [ ! -d "$DEST" ]; then
  log "skip: $DEST is not there (NAS not mounted?)"
  exit 0
fi

# Every Steam library folder (the main one plus those in libraryfolders.vdf).
libraries=("$STEAM")
vdf="$STEAM/steamapps/libraryfolders.vdf"
if [ -f "$vdf" ]; then
  while IFS= read -r p; do libraries+=("$p"); done \
    < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)"[[:space:]]*$/\1/p' "$vdf")
fi

rsync_opts=(-rt --ignore-existing "${dry[@]}")
copied=0
declare -A seen=()
for lib in "${libraries[@]}"; do
  music="$lib/steamapps/music"
  [ -d "$music" ] || continue
  real=$(realpath "$music")
  [ -z "${seen[$real]:-}" ] || continue
  seen[$real]=1

  for album in "$music"/*/; do
    [ -d "$album" ] || continue
    name=$(basename "$album")
    if [ -d "$album/flac" ]; then
      # FLAC tracks, plus loose files from the album folder itself (no subfolders).
      rsync "${rsync_opts[@]}" "$album/flac/" "$DEST/$name/"
      rsync "${rsync_opts[@]}" --exclude='*/' "$album" "$DEST/$name/"
    else
      rsync "${rsync_opts[@]}" "$album" "$DEST/$name/"
    fi
    copied=$((copied + 1))
  done
done

log "done: $copied album(s) checked${dry:+ (dry run)}"
