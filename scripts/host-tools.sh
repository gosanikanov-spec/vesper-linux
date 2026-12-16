#!/usr/bin/env bash
# Stage 1: build pacman for the *build host* (linked against the host's libs).
# It provides makepkg, repo-add and pacman itself, used to build Vesper's packages
# and to "pacstrap" the live root. Nothing from here ends up in the distro.
set -euo pipefail
. "$(dirname "$0")/common.sh"

[[ -x $HOSTTOOLS/usr/bin/pacman ]] && { msg "host pacman already built"; exit 0; }

ver=$(src_version pacman)
b=$WORK/build/host-pacman
rm -rf "$b"; mkdir -p "$b"
tar -xf "$SRCDEST/$(src_file pacman)" -C "$b"
cd "$b/pacman-$ver"

msg "building host pacman $ver"
LDFLAGS="-Wl,-rpath,$HOSTTOOLS/usr/lib" meson setup build \
    --libdir=lib --prefix="$HOSTTOOLS/usr" --sysconfdir="$HOSTTOOLS/etc" --localstatedir="$HOSTTOOLS/var" \
    -Dbuildtype=release -Ddoc=disabled -Dgpgme=disabled -Di18n=false \
    -Dscriptlet-shell=/usr/bin/bash -Dpkg-ext=.pkg.tar.zst -Dsrc-ext=.src.tar.gz \
    -Dfile-seccomp=disabled >/dev/null
ninja -C build -j"$JOBS" >/dev/null
ninja -C build install >/dev/null
msg2 "installed to $HOSTTOOLS"
