{ pkgs, ... }: {
  # Autistic.nix or something idk
  home.packages = [
    pkgs.inkscape
    pkgs.krita
    pkgs.fontforge-gtk
  ];
}
