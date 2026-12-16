# Vesper desktop session environment; starts Hyprland on tty1 for regular users.
VD=/nix/var/nix/profiles/vesper-desktop
if [ -d "$VD/bin" ]; then
    case ":$PATH:" in *":$VD/bin:"*) ;; *) PATH="$PATH:$VD/bin" ;; esac
    export PATH
    export XDG_DATA_DIRS="$VD/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
    export XDG_CONFIG_DIRS="/etc/xdg:$VD/etc/xdg"
    export FONTCONFIG_FILE=/etc/fonts/fonts.conf
    export LIBSEAT_BACKEND=seatd
    if [ -z "$XDG_RUNTIME_DIR" ]; then
        XDG_RUNTIME_DIR="/tmp/xdg-runtime-$(id -u)"
        mkdir -p -m 0700 "$XDG_RUNTIME_DIR"
        export XDG_RUNTIME_DIR
    fi
    if [ "$(id -u)" -ne 0 ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = /dev/tty1 ] &&
       [ ! -e "$HOME/.config/vesper/no-autostart" ]; then
        exec Hyprland > "$XDG_RUNTIME_DIR/hyprland.log" 2>&1
    fi
fi
unset VD
