# Vesper Linux installation guide

This guide follows the shape of the Arch Linux installation guide. Everything
here works **offline**: the install medium carries the whole `[core]`
repository under `/srv/vesper`, and `pacstrap` copies it to the new system.

## 1. Pre-installation

### 1.1 Boot the live environment

Boot the ISO (BIOS or UEFI). You are logged in as `root` automatically and
land in a bash shell:

    [root@vesperiso ~]#

### 1.2 Verify the boot mode

    cat /sys/firmware/efi/fw_platform_size

`64` means UEFI. If the file does not exist you booted in BIOS (legacy) mode.

### 1.3 Connect to the internet (optional)

Wired interfaces get an address via DHCP at boot. Check with:

    ip addr
    ping -c 3 example.com

You only need the network for Nix (see section 5); pacman installs from the
local repository.

### 1.4 Update the system clock

    hwclock -s -u
    date

### 1.5 Partition the disks

List disks with `lsblk` or `fdisk -l`, then partition with `cfdisk` or `fdisk`.

**UEFI with GPT**

| Mount point | Partition                 | Type       | Size        |
|-------------|---------------------------|------------|-------------|
| `/boot`     | `/dev/vda1`               | EFI System | 512 MiB     |
| `[SWAP]`    | `/dev/vda2`               | Linux swap | 2 GiB       |
| `/`         | `/dev/vda3`               | Linux root | rest        |

**BIOS with GPT**: create a 1 MiB partition of type *BIOS boot* for GRUB, then
swap and root as above (no `/boot` partition needed).

**BIOS with MBR**: a single bootable Linux partition (plus optional swap).

### 1.6 Format the partitions

    mkfs.ext4 /dev/vda3
    mkswap /dev/vda2
    mkfs.fat -F 32 /dev/vda1      # UEFI only

### 1.7 Mount the file systems

    mount /dev/vda3 /mnt
    mount --mkdir /dev/vda1 /mnt/boot   # UEFI only
    swapon /dev/vda2

## 2. Installation

### 2.1 Install essential packages

    pacstrap /mnt base linux nano grub

Add `nix` to get the Nix package manager next to pacman, and `vesper-desktop`
for the Hyprland desktop (see section 5).

## 3. Configure the system

### 3.1 Fstab

    genfstab -U /mnt >> /mnt/etc/fstab

`-U` is fine for every mount point except `/`, which the kernel resolves
itself (Vesper boots without an initramfs). The bootloader is configured to
pass `root=PARTUUID=...`, so nothing else is needed.

### 3.2 Chroot

    vesper-chroot /mnt          # arch-chroot works too

### 3.3 Time

Vesper keeps the system and hardware clock in UTC (`HARDWARECLOCK` in
`/etc/rc.conf`). Set a timezone for your shell with e.g. `TZ=CET-1CEST` in
`/etc/profile.d/tz.sh`.

    hwclock -w -u

### 3.4 Network configuration

    echo myhostname > /etc/hostname

Wired DHCP is enabled by default (`svc list` shows the `network` service).

### 3.5 Root password and a user

    passwd
    adduser -D -s /bin/bash alice
    addgroup alice wheel
    addgroup alice video; addgroup alice input; addgroup alice seat
    passwd alice

### 3.6 Boot loader

**UEFI**

    grub-install --target=x86_64-efi --efi-directory=/boot --removable
    grub-mkconfig -o /boot/grub/grub.cfg

(`--removable` installs to `\EFI\BOOT\BOOTX64.EFI`, which every firmware
boots without NVRAM entries.)

**BIOS**

    grub-install --target=i386-pc /dev/vda
    grub-mkconfig -o /boot/grub/grub.cfg

## 4. Reboot

    exit
    umount -R /mnt
    reboot

Log in as root, and you are on your new Vesper Linux system.

## 5. Post-installation

### Services

Vesper uses busybox init with simple rc scripts; `svc` plays the role of
`systemctl`:

    svc list
    svc enable crond
    svc start crond

### pacman

    pacman -Syu              # update from the configured repositories
    pacman -S nano           # install
    pacman -Rns nano         # remove
    pacman -Qi bash          # query

Repositories are configured in `/etc/pacman.conf` and
`/etc/pacman.d/mirrorlist`. To build packages yourself, see the `packages/`
directory of the Vesper source tree; every package is an ordinary PKGBUILD.

### Nix

    pacman -S nix
    svc start nix-daemon
    nix run nixpkgs#hello
    nix profile install nixpkgs#ripgrep

Nix is installed in multi-user mode with 32 `nixbld` users, the sandbox
enabled and flakes switched on. Nix packages live in `/nix/store` and never
conflict with pacman packages.

### Hyprland desktop

    pacman -S vesper-desktop
    vesper-desktop-setup        # downloads Hyprland & co. through Nix (needs internet)

Log out and back in on tty1 and Hyprland starts automatically with Vesper's
Tokyo Night themed setup. See `docs/desktop.md` for the key bindings.
