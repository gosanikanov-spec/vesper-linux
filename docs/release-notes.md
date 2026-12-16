First build of **Vesper Linux**: an x86_64 distro built from source, managed by pacman, with an Arch-style install flow.

## Downloads

| File | What it is |
|------|------------|
| `vesper-<date>-x86_64.iso` | Live / install ISO (BIOS + UEFI, hybrid: `dd` to a USB stick or boot in a VM) |
| `vesper-core-repo-<date>-x86_64.tar` | The `[core]` pacman repository (all packages + `core.db`), to serve as a mirror |
| `SHA256SUMS` | Checksums |

## What's inside

- Linux 6.18 LTS, musl 1.2.5, busybox, bash 5.3, util-linux, e2fsprogs, GRUB 2.12
- pacman 7.1 with the whole `[core]` repo on the ISO, so installation works offline
- `pacstrap`, `genfstab`, `vesper-chroot` (`arch-chroot`), and `/root/installation_guide`
- `nix` package: Nix 2.36, multi-user, with `nix-daemon`
- `vesper-desktop` package: Hyprland 0.57 with a Tokyo Night, Omarchy-style setup (via Nix)

## Quick start

```bash
qemu-system-x86_64 -m 2G -enable-kvm -cdrom vesper-<date>-x86_64.iso \
    -drive file=disk.qcow2,if=virtio -nic user,model=virtio-net-pci
```

Then follow `docs/installation.md` (also at `/root/installation_guide` on the ISO).

## Tested

In QEMU: ISO boot (BIOS and UEFI); full install to disk with pacstrap, genfstab and grub-install; booting the installed system; pacman installs; Nix daemon and sandboxed builds; Hyprland session start with waybar.

## Known limitations

- Packages are unsigned (pacman built without gpgme; `SigLevel = Never`)
- No hosted online mirror yet (the repo tarball above can be served over HTTP)
- The desktop's wallpaper loading wasn't confirmed in the software-rendered VM test
