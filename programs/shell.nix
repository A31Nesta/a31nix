{ pkgs, ... }:
{
  # Aliases
  environment.shellAliases = {
    nrs = "nixos-rebuild switch --flake ~/.dotfiles/a31nix/ --sudo";
    nrt = "nixos-rebuild test --flake ~/.dotfiles/a31nix/ --sudo";
    nfu = "nix flake update --flake ~/.dotfiles/a31nix/";
  };

  # Fihh config
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting # Disable greeting
    '';
  };

  # Fish plugins
  environment.systemPackages = with pkgs; [
    (fishPlugins.pure.overrideAttrs (old: { doCheck = false; })) # Temporary: Test checks are failing in current Unstable (2026-12-28)
  ];
}
