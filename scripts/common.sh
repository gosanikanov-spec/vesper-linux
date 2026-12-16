# Shared settings for the Vesper Linux build scripts. Sourced, not executed.
TOPDIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
WORK=${WORK:-$TOPDIR/work}
SRCDEST=${SRCDEST:-$WORK/sources}
SYSROOT=$WORK/sysroot          # headers + static libs of already-built packages
HOSTTOOLS=$WORK/host           # build-host copy of pacman/makepkg/repo-add
REPODIR=$WORK/repo/x86_64      # the binary package repository ("core")
ROOTFS=$WORK/rootfs            # live system root, created with pacman
ISODIR=$WORK/iso
OUTDIR=$TOPDIR/out
BUILDUSER=${BUILDUSER:-builder}
JOBS=${JOBS:-$(nproc)}

msg()  { printf '\033[1;32m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
msg2() { printf '  \033[1;34m->\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m==> ERROR:\033[0m %s\n' "$*" >&2; exit 1; }

src_version() { awk -v n="$1" '$1==n{print $2}' "$TOPDIR/config/sources.conf"; }
src_file()    { local u; u=$(awk -v n="$1" '$1==n{print $3}' "$TOPDIR/config/sources.conf"); echo "${u##*/}"; }
