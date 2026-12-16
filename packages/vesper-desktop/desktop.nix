# The Vesper desktop, as one Nix environment installed into the profile
# /nix/var/nix/profiles/vesper-desktop by `vesper-desktop-setup`.
# Override the nixpkgs source with:  vesper-desktop-setup --nixpkgs <path-or-url>
{ nixpkgs ? builtins.fetchTarball "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz" }:
let
  pkgs = import nixpkgs { };
in
pkgs.buildEnv {
  name = "vesper-desktop";
  paths = with pkgs; [
    # compositor + Hyprland ecosystem
    hyprland hyprpaper hyprlock hypridle xdg-desktop-portal-hyprland
    # shell UI
    waybar wofi mako libnotify alacritty
    # utilities used by the key bindings
    grim slurp wl-clipboard brightnessctl yazi neovim firefox
    # audio
    pipewire wireplumber
    # session plumbing: device manager, seat manager, graphics drivers
    eudev seatd mesa libglvnd fontconfig
    # look
    nerd-fonts.caskaydia-mono noto-fonts noto-fonts-color-emoji adwaita-icon-theme
  ];
  pathsToLink = [ "/bin" "/share" "/lib" "/etc" "/libexec" ];
  extraOutputsToInstall = [ "out" "bin" "lib" "drivers" ];
  ignoreCollisions = true;
}
