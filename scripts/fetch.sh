#!/usr/bin/env bash
# Download every upstream source tarball listed in config/sources.conf into $SRCDEST
# and verify it against config/sources.sha256 (pinned on first successful fetch).
set -euo pipefail
. "$(dirname "$0")/common.sh"

mkdir -p "$SRCDEST"
sumfile="$TOPDIR/config/sources.sha256"
touch "$sumfile"
failed=()

while read -r name ver url mirror; do
    [[ -z "$name" || "$name" == \#* ]] && continue
    file="${url##*/}"
    if [[ ! -f "$SRCDEST/$file" ]]; then
        msg "fetch $name $ver"
        if ! curl -fsSL --retry 4 --retry-delay 3 -o "$SRCDEST/$file.part" "$url" &&
           ! { [[ -n "$mirror" ]] && msg2 "trying mirror" &&
               curl -fsSL --retry 4 --retry-delay 3 -o "$SRCDEST/$file.part" "$mirror"; }; then
            failed+=("$name"); rm -f "$SRCDEST/$file.part"; continue
        fi
        mv "$SRCDEST/$file.part" "$SRCDEST/$file"
    fi
    sum=$(sha256sum "$SRCDEST/$file" | cut -d' ' -f1)
    if pinned=$(awk -v f="$file" '$2==f{print $1}' "$sumfile") && [[ -n "$pinned" ]]; then
        [[ "$pinned" == "$sum" ]] || die "checksum mismatch for $file"
    else
        echo "$sum  $file" >> "$sumfile"
    fi
done < "$TOPDIR/config/sources.conf"
(( ${#failed[@]} == 0 )) || die "could not download: ${failed[*]}"
msg "all sources present and verified"
