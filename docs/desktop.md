# The Vesper desktop (Hyprland)

`vesper-desktop` is a Hyprland setup in the spirit of Omarchy: a tiling
compositor with a thin waybar, a Tokyo Night palette, a centered launcher and
the familiar `SUPER` key bindings. The configs are Vesper's own. The wallpaper is
*Darkest Hour* by Risto Saukonpää, from KDE's plasma-workspace-wallpapers
(LGPL-3.0).

![Vesper Hyprland desktop in QEMU](screenshots/hyprland-desktop.png)

*Hyprland 0.57 on Vesper in QEMU (software rendering via llvmpipe).*

## Why Nix?

Vesper's base system is a small, static, musl-based userland. A modern Wayland
desktop needs Mesa, LLVM, libinput, udev and a C++26 toolchain, all dynamically
linked. Vesper doesn't rebuild that stack. It takes it from **nixpkgs**, through
the `nix` package, and keeps it in its own profile at
`/nix/var/nix/profiles/vesper-desktop`. pacman owns the configuration, the
services and the installer; Nix owns the graphical programs. The two never
touch each other's files.

## Install

```bash
pacman -S vesper-desktop          # pulls in nix
vesper-desktop-setup              # downloads ~840 MiB from cache.nixos.org
adduser -D -s /bin/bash alice     # Hyprland is started for regular users
passwd alice
for g in seat video input audio render wheel; do addgroup alice $g; done
```

Log in as that user on **tty1** and Hyprland starts. To stay on the console,
create `~/.config/vesper/no-autostart`.

`vesper-desktop-setup` does the following:

* builds the environment from `/usr/share/vesper-desktop/desktop.nix` with
  `nixos-unstable` (pin another nixpkgs with `--nixpkgs <expr>`)
* switches the device manager from busybox `mdev` to `udev` (eudev, from the
  profile) and enables `seatd`. libinput and Hyprland need both.
* links `/run/opengl-driver` to the profile at every boot, so Nix-built
  programs find Mesa's GPU drivers
* copies the configs from `/etc/skel/.config` to existing users

Run it again at any time to update the desktop to the latest nixpkgs.

## What's included

| Role              | Program                        |
|-------------------|--------------------------------|
| Compositor        | Hyprland                       |
| Bar               | waybar                         |
| Launcher          | wofi                           |
| Notifications     | mako                           |
| Terminal          | alacritty                      |
| Lock / idle       | hyprlock, hypridle             |
| Wallpaper         | hyprpaper                      |
| Files / editor    | yazi, neovim                   |
| Browser           | firefox                        |
| Screenshots       | grim + slurp + wl-clipboard    |
| Audio             | pipewire + wireplumber         |
| Font              | CaskaydiaMono Nerd Font, Noto  |

## Key bindings

| Keys                    | Action                          |
|-------------------------|---------------------------------|
| `SUPER + Return`        | terminal                        |
| `SUPER + Space`         | application launcher            |
| `SUPER + B`             | browser                         |
| `SUPER + F`             | file manager (yazi)             |
| `SUPER + N`             | editor (neovim)                 |
| `SUPER + W`             | close window                    |
| `SUPER + V`             | toggle floating                 |
| `SUPER + J`             | toggle split direction          |
| `SUPER + Shift + F`     | fullscreen                      |
| `SUPER + 1..9`          | switch workspace                |
| `SUPER + Shift + 1..9`  | move window to workspace        |
| `SUPER + arrows`        | move focus                      |
| `SUPER + Shift + arrows`| swap windows                    |
| `SUPER + Tab`           | next workspace                  |
| `SUPER + Escape`        | lock screen                     |
| `SUPER + Shift + Escape`| exit Hyprland                   |
| `SUPER + Ctrl + Escape` | restart waybar                  |
| `SUPER + K`             | show all key bindings           |
| `Print` / `Shift+Print` | screenshot region / full screen |

Configs live in `~/.config/{hypr,waybar,wofi,mako,alacritty}`. Hyprland 0.57+
is configured in Lua: `~/.config/hypr/hyprland.lua`. Check it with
`Hyprland --verify-config`.
