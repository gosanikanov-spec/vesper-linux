# Nix: put ~/.nix-profile and the default profile on PATH, set NIX_SSL_CERT_FILE
if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi
