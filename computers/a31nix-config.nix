{ pkgs, ... }:
{
  # Hardware Config
  imports = [
    ./a31nix-hardware.nix
  ];

  # Enable hardware graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    # Extra packages for 64-bit
    extraPackages = with pkgs; [
      mesa
      vulkan-loader
      libGL
      libGLU # for very old pre-2005 OpenGL games
    ];
    # Extra packages for 32-bit
    extraPackages32 = with pkgs.pkgsi686Linux; [
      mesa
      vulkan-loader
      libGL
      libGLU
    ];
  };

  hardware.amdgpu = {
    opencl.enable = true;
  };

  # Globally enable ROCm. Hope that the cache has the binaries :)
  # nixpkgs.config.rocmSupport = true;

  # Virt Manager with passthrough (only in A31Nix because it has 2 GPUs)
  virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        swtpm.enable = true;   # emulated TPM (Win11)
      };
    };
    programs.virt-manager.enable = true;
    users.users.a31nesta.extraGroups = [ "libvirtd" ];

  # Maybe fixes eep mode for real this time??
  systemd.services.systemd-suspend.environment = {
    SYSTEMD_SLEEP_FREEZE_USER_SESSIONS = "false";
  };

  environment.systemPackages = with pkgs; [
    ntfs3g
  ];

  # Static IP for A31Nix
  networking = {
    interfaces.eno1 = {
      ipv4.addresses = [
        {
          # 1735 - 1105 = 630
          # 630 -> 63
          address = "192.168.1.63";
          prefixLength = 24;
        }
      ];
    };
    defaultGateway = "192.168.1.1";
    nameservers = [
      "1.1.1.1"
      "8.8.8.8"
    ];
    useDHCP = false;
  };

  # State Version
  # -------------
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
