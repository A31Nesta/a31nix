# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, ... }:

{
  # Configurations in other files
  imports = [
    ./programs/shell.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # linuxPackages_latest (kernel 7.4), extended with the vmware modules
  # workaround described at virtualisation.vmware.host below. This option
  # can only be defined once per config, so the override lives here.
  boot.kernelPackages = pkgs.linuxPackages_latest.extend (
    final: prev: {
      vmware = prev.vmware.overrideAttrs (
        old: {
          postInstall =
            (old.postInstall or "")
            + ''
              find "$out/lib/modules" -type f -name '*.ko*' ! -name '*.cer' | while read -r mod; do
                base="''${mod%.xz}"
                base="''${base%.zst}"
                touch "$base.cer"
              done
            '';
        }
      );
    }
  );

  powerManagement.enable = true;

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # NOCTALIA SHELL CONFIG
  # ---------------------
  # Bluetooth (bluetooth works without this for some reason lmao)
  hardware.bluetooth.enable = true;
  # Power Profiles Daemon
  services.power-profiles-daemon.enable = true;
  # Upower
  services.upower.enable = true;

  # ---------------------

  # Set your time zone.
  time.timeZone = "Europe/Madrid";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  # services.desktopManager.gnome.enable = true;

  # Enable the COSMIC desktop environment
  # services.displayManager.cosmic-greeter.enable = true;
  # services.desktopManager.cosmic.enable = true;
  services.system76-scheduler.enable = true;

  # Niri and other config
  programs.niri.enable = true;
  security.polkit.enable = true;
  services.libinput.enable = true;

  programs.thunar.enable = true;
  programs.xfconf.enable = true;

  # For development shells :)
  programs.direnv.enable = true;

  services.gnome.gnome-keyring.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "altgr-intl";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.a31nesta = {
    isNormalUser = true;
    description = "A31Nesta";
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "uucp"
      "plugdev"
      "dialout"
      "kvm"
      "video"
      "render"
    ];
  };

  # Install other programs
  programs.firefox.enable = true;

  # The vmmon/vmnet modules built here need the .ko.cer workaround in the
  # boot.kernelPackages override at the top of this file: NixOS 26.11+
  # aggregates per-module signature certificates and the vmware modules
  # package ships none (NixOS/nixpkgs#575192, vmware-specific #599366,
  # unfixed upstream). Remove the override once nixpkgs fixes it.
  virtualisation.vmware.host.enable = true;

  # Fonts
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [
    "root"
    "a31nesta"
  ];


  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    git
    neovim
    wget
    home-manager
    xwayland-satellite
    file
    nix-sweep

    # Unzip files in Dolphin
    zip
    unzip
    kdePackages.ark

    weston # For calibration and other tools
    libinput
    gparted

    wl-mirror
    jq
    fluidsynth

    kdePackages.plasma-workspace
    kdePackages.kservice
    kdePackages.kio
    kdePackages.qtsvg
    kdePackages.dolphin

    blender

    ddcutil

    qemu
    quickemu
  ];

  # For Zed LSPs to work we enable this:
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      bzip2
    ];
  };

  # Fix for Laptop, shouldn't be necessary
  # environment.variables = {
  #     GSK_RENDERER = "ngl";
  # };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  programs.ssh.extraConfig = ''
    Host eu.nixbuild.net
    ServerAliveInterval 60
    IdentityFile /home/a31nesta/.ssh/nixbuild
  '';

  programs.ssh.knownHosts = {
    nixbuild = {
      hostNames = [ "eu.nixbuild.net" ];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
    };
  };

  # List services that you want to enable:
  services.flatpak.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gnome ];
    config.common.default = "gtk";
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    22
    3000
    5173

    # For things in general:
    2840
    8090
    8091
    8092
    8093
    8094
    8095
  ];
  networking.firewall.allowedUDPPorts = [ 10137 ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
}
