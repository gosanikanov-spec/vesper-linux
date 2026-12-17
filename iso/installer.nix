# The graphical installer environment for the Vesper install medium:
# Calamares inside the cage kiosk compositor, plus eudev for input devices.
# Built on the build host with Nix and shipped on the ISO as a squashfs (/nix).
{ nixpkgs ? builtins.fetchTarball "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz" }:
let
  pkgs = import nixpkgs { };
in
pkgs.buildEnv {
  name = "vesper-installer";
  paths = with pkgs; [
    calamares cage eudev seatd dbus polkit kdePackages.kpmcore
    # KPMcore's root helper only runs tools from these exact nixpkgs store
    # paths ("trusted prefixes"); NixOS has them system-wide, Vesper ships them here
    e2fsprogs dosfstools util-linux
    kdePackages.qtwayland kdePackages.breeze-icons
    dejavu_fonts noto-fonts fontconfig
    grim
  ];
  pathsToLink = [ "/bin" "/share" "/lib" "/etc" ];
  extraOutputsToInstall = [ "out" "bin" "lib" ];
  ignoreCollisions = true;
}
