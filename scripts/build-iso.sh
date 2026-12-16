#!/usr/bin/env bash
# Stage 3: create the live root with pacman (like pacstrap), pack it into an
# initramfs and wrap kernel + initramfs + GRUB into a hybrid BIOS/UEFI ISO.
set -euo pipefail
. "$(dirname "$0")/common.sh"

[[ $EUID -eq 0 ]] || die "must run as root"
export PATH="$HOSTTOOLS/usr/bin:$PATH"
date=$(date +%Y.%m.%d)
iso_name="vesper-$date-x86_64.iso"

# pacman config for the build: only our own repo, no download sandbox
conf=$WORK/pacman-iso.conf
cat > "$conf" <<CONF
[options]
Architecture = x86_64
DBPath = $ROOTFS/var/lib/pacman/
LogFile = $ROOTFS/var/log/pacman.log
HookDir = $ROOTFS/etc/pacman.d/hooks/
# keep the live root (which lives in RAM) small; installed systems get everything
NoExtract = usr/include/* usr/lib/*.a usr/share/man/* usr/share/doc/* usr/share/info/*
SigLevel = Never
DisableSandbox
DownloadUser =
[core]
Server = file://$REPODIR
CONF
sed -i '/^DownloadUser =$/d' "$conf"

msg "Installing live root to $ROOTFS"
rm -rf "$ROOTFS"; mkdir -p "$ROOTFS"/etc/pacman.d/hooks "$ROOTFS"/var/log "$ROOTFS"/var/lib/pacman "$ROOTFS"/var/cache/pacman/pkg "$WORK/build/iso-pkgcache"
mapfile -t pkgs < <(grep -v '^\s*#' "$TOPDIR/iso/packages.x86_64" | sed '/^\s*$/d')
pacman -r "$ROOTFS" --config "$conf" --cachedir "$WORK/build/iso-pkgcache" \
       -Sy --noconfirm "${pkgs[@]}"

msg "Applying airootfs overlay"
cp -a "$TOPDIR/iso/airootfs/." "$ROOTFS/"
cp "$TOPDIR/docs/installation.md" "$ROOTFS/root/installation_guide"
chmod 0750 "$ROOTFS/root"

msg "Copying the [core] repository into the live root (/srv/vesper)"
mkdir -p "$ROOTFS/srv/vesper/core/os"
rm -rf "$ROOTFS/srv/vesper/core/os/x86_64"
mkdir -p "$ROOTFS/srv/vesper/core/os/x86_64"
# only the package files the repo database currently references (no stale versions)
bsdtar -xOf "$REPODIR/core.db" '*/desc' | awk '/^%FILENAME%$/{getline; print}' |
    while read -r f; do cp "$REPODIR/$f" "$ROOTFS/srv/vesper/core/os/x86_64/"; done
cp -L "$REPODIR/core.db" "$ROOTFS/srv/vesper/core/os/x86_64/core.db"
cp -L "$REPODIR/core.files" "$ROOTFS/srv/vesper/core/os/x86_64/core.files"
rm -rf "$ROOTFS/var/cache/pacman/pkg/"*

msg "Building ISO tree"
rm -rf "$ISODIR"; mkdir -p "$ISODIR/boot/grub" "$OUTDIR"
cp "$ROOTFS/boot/vmlinuz-linux" "$ISODIR/boot/vmlinuz-linux"
cp "$TOPDIR/iso/grub/grub.cfg" "$ISODIR/boot/grub/grub.cfg"
msg2 "packing initramfs (zstd)"
chmod 0755 "$ROOTFS"   # the archive's "." entry becomes the mode of / itself
(cd "$ROOTFS" && find . -path ./boot -prune -o -print0 |
    cpio --null -o -H newc --quiet | zstd -T0 -19 -q) > "$ISODIR/boot/initramfs-live.img"
msg2 "initramfs: $(du -h "$ISODIR/boot/initramfs-live.img" | cut -f1)"

msg "Creating hybrid ISO image"
grub-mkrescue -o "$OUTDIR/$iso_name" "$ISODIR" -- -volid "VESPER_$(date +%Y%m)" 2>&1 | grep -v '^xorriso\|^Drive current\|^Media\|^libisofs' || true
ln -sf "$iso_name" "$OUTDIR/vesper-latest-x86_64.iso"
msg "Done: $OUTDIR/$iso_name ($(du -h "$OUTDIR/$iso_name" | cut -f1))"
