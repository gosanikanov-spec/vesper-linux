# Vesper Linux

An x86_64 Linux distribution built **from source**, managed by **pacman**, with
an Arch-style terminal experience. Nix runs alongside pacman, and an
Omarchy-style Hyprland desktop (Tokyo Night) is one command away.

```
Vesper Linux 6.18.68-vesper (tty1)

vesperiso login: root (automatic login)
[root@vesperiso ~]# pacstrap /mnt base linux nano grub
```

## What's in it

| Layer          | Vesper                                                          |
|----------------|-----------------------------------------------------------------|
| Kernel         | Linux 6.18 LTS, all drivers built in (no initramfs needed)      |
| C library      | musl 1.2.5, every userland binary statically linked             |
| Userland       | busybox, bash 5.3, util-linux, e2fsprogs, dosfstools, nano      |
| Package manager| **pacman 7.1** + makepkg; every package is a PKGBUILD in `packages/` |
| Init           | busybox init + rc scripts, `svc` service manager (`vesper-rc`)  |
| Bootloader     | Limine 10.8 on the ISO (BIOS + UEFI); GRUB 2.12 or Limine for installs |
| Install tools  | `pacstrap`, `genfstab`, `vesper-chroot` (`arch-chroot`)         |
| Extra packages | `nix` (Nix 2.36, multi-user daemon)                             |
| Desktop        | `vesper-desktop`: Hyprland, waybar, wofi, mako, alacritty, hyprlock (via Nix) |

The live ISO feels like Arch's: root is logged in automatically, the prompt is
`[root@vesperiso ~]#`, and `/root/installation_guide` walks through the install.
The whole `[core]` repository is on the ISO under `/srv/vesper`, so
installation and `pacman -S` work **offline**.

## Building

Requires an x86_64 Linux build host (tested on Ubuntu 24.04) running as root.

```bash
sudo apt install build-essential meson ninja-build pkg-config bison flex bc cpio rsync \
     gawk libarchive-dev libarchive-tools libcurl4-openssl-dev libssl-dev libelf-dev \
     fakeroot zstd xorriso mtools grub-pc-bin grub-efi-amd64-bin qemu-system-x86 ovmf
```

```bash
sudo ./build.sh
```

The stages:

1. `scripts/fetch.sh` downloads the upstream tarballs listed in
   `config/sources.conf` and checks them against `config/sources.sha256`.
2. `scripts/host-tools.sh` builds pacman/makepkg/repo-add for the build host.
3. `scripts/build-packages.sh` runs `makepkg` (as an unprivileged `builder`
   user) for every package in `config/build-order`. musl is built first. Every
   later package is compiled with `vesper-cc`, a gcc wrapper that points at the
   musl sysroot, then indexed with `repo-add` into `work/repo/x86_64/core.db`.
4. `scripts/build-iso.sh` uses pacman to install `iso/packages.x86_64` into a
   live root, applies the `iso/airootfs` overlay, packs it as an initramfs and
   builds a hybrid BIOS/UEFI ISO in `out/`.

A full build takes about 30–40 minutes on 4 cores. Rebuild one package with
`sudo ./build.sh packages <name>`, then `sudo ./build.sh iso`.

## Trying it

```bash
qemu-system-x86_64 -m 2G -enable-kvm -cdrom out/vesper-latest-x86_64.iso \
    -drive file=disk.qcow2,if=virtio -nic user,model=virtio-net-pci
```

Then follow [docs/installation.md](docs/installation.md).

## Day-to-day

```bash
pacman -Syu                   # update
pacman -S nix                 # install Nix
svc list                      # services (systemctl equivalent)
svc enable nix-daemon
nix run nixpkgs#hello
```

## Hyprland desktop

```bash
pacman -S vesper-desktop
vesper-desktop-setup          # fetches Hyprland & co. from the Nix binary cache
```

Log in as a regular user on tty1 and Hyprland starts. See
[docs/desktop.md](docs/desktop.md) for the key bindings and how it works.

## Repository layout

```
build.sh                  top-level driver
config/                   sources, checksums, makepkg.conf, build order
scripts/                  build stages
packages/<name>/PKGBUILD  one directory per pacman package
iso/                      live-ISO profile (package list, overlay, GRUB menu)
docs/                     installation guide, desktop guide
```

## Notes and limitations

- pacman is built without gpgme, so packages are not signed (`SigLevel = Never`).
  Integrity still comes from the checksums in the repo database.
- There is no hosted online mirror yet. Serve `work/repo` over HTTP and add it
  to `/etc/pacman.d/mirrorlist` to update installed systems.
- The musl source is fetched from Ubuntu's archive when musl.libc.org is
  unreachable. The tarball is byte-identical upstream and checksum-pinned.
