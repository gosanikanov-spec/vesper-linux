# Vesper desktop session environment; starts Hyprland on tty1 for regular users.
VD=/nix/var/nix/profiles/vesper-desktop
if [ -d "$VD/bin" ]; then
    case ":$PATH:" in *":$VD/bin:"*) ;; *) PATH="$PATH:$VD/bin" ;; esac
    export PATH
    export XDG_DATA_DIRS="$VD/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
    export XDG_CONFIG_DIRS="/etc/xdg:$VD/etc/xdg"
    export FONTCONFIG_FILE=/etc/fonts/fonts.conf
    export LIBSEAT_BACKEND=seatd
    # Virtual GPUs without 3D (QEMU virtio-gpu without virgl, bochs, qxl,
    # firmware framebuffers): let Mesa render in software via kms_swrast.
    for card in /sys/class/drm/card[0-9]; do
        drv=$(basename "$(readlink "$card/device/driver" 2>/dev/null)" 2>/dev/null)
        case $drv in
            virtio_gpu|virtio-pci)
                feat=$(cat "$card/device/features" 2>/dev/null || cat "$card"/device/virtio*/features 2>/dev/null)
                [ "${feat%"${feat#?}"}" = 1 ] || export MESA_LOADER_DRIVER_OVERRIDE=kms_swrast ;;
            bochs-drm|qxl|simple-framebuffer|simpledrm|cirrus|vmwgfx)
                export MESA_LOADER_DRIVER_OVERRIDE=kms_swrast ;;
        esac
        break
    done
    if [ -z "$XDG_RUNTIME_DIR" ]; then
        XDG_RUNTIME_DIR="/tmp/xdg-runtime-$(id -u)"
        mkdir -p -m 0700 "$XDG_RUNTIME_DIR"
        export XDG_RUNTIME_DIR
    fi
    if [ "$(id -u)" -ne 0 ] && [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = /dev/tty1 ] &&
       [ ! -e "$HOME/.config/vesper/no-autostart" ]; then
        if command -v start-hyprland >/dev/null 2>&1; then
            exec start-hyprland > "$XDG_RUNTIME_DIR/hyprland.log" 2>&1
        fi
        exec Hyprland > "$XDG_RUNTIME_DIR/hyprland.log" 2>&1
    fi
fi
unset VD
