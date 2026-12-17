# Live medium: open the graphical installer once on tty1 (exit it to get the
# Arch-style console; run `vesper-installer` to open it again).
if [ "$(id -u)" = 0 ] && [ "$(tty)" = /dev/tty1 ] && [ -x /nix/vesper-installer/bin/calamares ] &&
   [ ! -e /run/vesper-installer-started ] && ! grep -qw vesper.nogui /proc/cmdline; then
    : > /run/vesper-installer-started
    echo "Starting the graphical installer (log: /var/log/vesper-installer.log)..."
    vesper-installer || echo "The graphical installer exited; you are in the console. Run 'vesper-installer' to retry."
fi
