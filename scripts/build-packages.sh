#!/usr/bin/env bash
# Stage 2: build every package in config/build-order with makepkg, collect the
# results in the "core" repository ($REPODIR) and unpack each into $SYSROOT so
# later packages can link against it.
#   usage: build-packages.sh [pkg ...]     (default: everything, skipping up-to-date)
set -euo pipefail
. "$(dirname "$0")/common.sh"

export PATH="$HOSTTOOLS/usr/bin:$PATH"
MAKEPKG_CONF=$WORK/makepkg.conf
TC=$WORK/toolchain

[[ $EUID -eq 0 ]] || die "run as root (makepkg itself runs as the unprivileged '$BUILDUSER' user)"
id "$BUILDUSER" &>/dev/null || useradd -m -r "$BUILDUSER"

mkdir -p "$REPODIR" "$SYSROOT" "$WORK/build/pkgs" "$WORK/logs"
chown "$BUILDUSER" "$REPODIR" "$WORK/build/pkgs" "$SRCDEST"
sed -e "s|@TOOLCHAIN@|$TC|g" -e "s|@JOBS@|$JOBS|g" "$TOPDIR/config/makepkg.conf.in" > "$MAKEPKG_CONF"

as_builder() {
    runuser -u "$BUILDUSER" -- env -i HOME="/home/$BUILDUSER" TERM=dumb \
        PATH="$TC/bin:$HOSTTOOLS/usr/bin:/usr/local/bin:/usr/bin:/bin" \
        SRCDEST="$SRCDEST" PKGDEST="$REPODIR" BUILDDIR="$WORK/build/makepkg" \
        VESPER_SYSROOT="$SYSROOT" VESPER_TOOLCHAIN="$TC" \
        PKG_CONFIG="$TC/bin/vesper-pkg-config" \
        "$@"
}

build_one() {
    local p=$1 dir=$WORK/build/pkgs/$1
    [[ -f $TOPDIR/packages/$p/PKGBUILD ]] || die "no PKGBUILD for $p"
    rm -rf "$dir"; cp -r "$TOPDIR/packages/$p" "$dir"; chown -R "$BUILDUSER" "$dir"
    mkdir -p "$WORK/build/makepkg"; chown "$BUILDUSER" "$WORK/build/makepkg"

    mapfile -t files < <(cd "$dir" && as_builder makepkg --config "$MAKEPKG_CONF" --packagelist)
    (( ${#files[@]} )) || die "makepkg --packagelist failed for $p"
    local all_built=1 f
    for f in "${files[@]}"; do [[ -f $f ]] || all_built=0; done
    if (( all_built )) && [[ -z ${FORCE:-} ]]; then
        msg2 "$p is up to date"
    else
        msg "building $p"
        if ! (cd "$dir" && as_builder makepkg --config "$MAKEPKG_CONF" -f --nodeps --noconfirm) \
                > "$WORK/logs/$p.log" 2>&1; then
            tail -n 40 "$WORK/logs/$p.log"
            die "$p failed, full log: $WORK/logs/$p.log"
        fi
    fi
    for f in "${files[@]}"; do
        # make headers / static libs available to the following builds
        # (system-layout and data-only packages are not needed there)
        case $p in filesystem|linux|nix|base|grub|vesper-*) ;; *)
        bsdtar -xpf "$f" -C "$SYSROOT" --exclude '.PKGINFO' --exclude '.BUILDINFO' \
            --exclude '.MTREE' --exclude '.INSTALL' --exclude '.CHANGELOG' ;;
        esac
        repo-add -q "$REPODIR/core.db.tar.gz" "$f"
    done
    # the musl compiler wrapper can only exist once musl is in the sysroot
    [[ $p == musl ]] && "$TOPDIR/scripts/toolchain.sh"
    return 0
}

if (( $# )); then pkgs=("$@"); else
    mapfile -t pkgs < <(grep -v '^\s*#' "$TOPDIR/config/build-order" | sed '/^\s*$/d')
fi
if [[ -f $SYSROOT/usr/lib/libc.a ]]; then "$TOPDIR/scripts/toolchain.sh" >/dev/null; fi

for p in "${pkgs[@]}"; do build_one "$p"; done
msg "repository: $REPODIR"
