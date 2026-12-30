{
  description = "A31Nesta's NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home Manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Quickshell and Noctalia
    quickshell = {
      url = "github:outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hyprland (latest)
    # hyprland.url = "github:hyprwm/Hyprland";
    hyprland.url = "github:hyprwm/Hyprland";

    # Zen Browser
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dolphin Overlay
    # https://github.com/rumboon/dolphin-overlay
    # dolphin-overlay.url = "github:rumboon/dolphin-overlay";
    dolphin-overlay.url = "github:MattiDragon/dolphin-overlay"; # TODO: Remove this once the PR gets merged (https://github.com/rumboon/dolphin-overlay/pull/5)

    llama-cpp = {
      url = "github:ggerganov/llama.cpp";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rusting-strata = {
      url = "github:a31nesta/rusting-strata-rocm-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    radiance = {
      url = "github:a31nesta/radiance-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      # Temporary: The actual URL is: "github:NousResearch/hermes-agent"
      url = "github:lassulus/hermes-agent/fix/nix-patchelf-version";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      commonModules = [
        # Common config
        ./configuration.nix
        # Noctalia, Zen, Blender...
        ./programs/flake-general.nix

        # Dolphin Overlay
        { nixpkgs.overlays = [ inputs.dolphin-overlay.overlays.default ]; }

        # Temporary: flit-core 4 migration broke hid-parser (needed by solaar).
        # Remove once nixpkgs is newer than 08188e7 (2026-12-26). Upstream fix: #607160
        {
          nixpkgs.overlays = [
            (final: prev:
              let
                relaxHidParser = py: py.overrideScope (self: super: {
                  hid-parser = super.hid-parser.overridePythonAttrs (old: {
                    postPatch = (old.postPatch or "") + ''
                      sed -i '/flit_core/s/<4/<5/' pyproject.toml
                    '';
                  });
                });
              in
              {
                python3Packages = relaxHidParser prev.python3Packages;
                python314Packages = relaxHidParser prev.python314Packages;
              }
            )
          ];
        }
      ];

      # Function to create a host by only focusing on the different files per host
      mkHost =
        {
          hostname,
          hostModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules =
            # Add common configs
            commonModules
            ++
              # Plus the per-device Home Manager configuration
              [
                home-manager.nixosModules.home-manager
                {
                  home-manager.useGlobalPkgs = true;
                  home-manager.useUserPackages = true;
                  home-manager.extraSpecialArgs = {
                    inherit inputs;
                  };
                  home-manager.users.a31nesta = ./users/a31nesta/${hostname}-home.nix;
                }
              ]
            ++
              # Plus the modules that are specific to that host
              hostModules
            ++
              # Plus a small config to set the hostname
              [ { networking.hostName = hostname; } ];
        };
    in
    {
      nixosConfigurations = {
        # Main system
        a31nix = mkHost {
          hostname = "a31nix";
          hostModules = [
            # Device-specific configuration
            ./computers/a31nix-config.nix
            # Engineer Gaming
            ./programs/gaming.nix
            # Vial
            ./programs/keyboard.nix
            # OpenRGB
            ./programs/openrgb.nix
            # Embedded development
            ./programs/embedded.nix
            # Slop Generator
            ./programs/slop.nix
            # Android development and shit
            # ./programs/android.nix

            # My fucking computer is dying, what the fuck
            ./programs/imploding.nix

            # Solaar configuration
            ./programs/solaar.nix
          ];
        };
        # Laptop configuration, same same but different config
        a31rye = mkHost {
          hostname = "a31rye";
          hostModules = [
            ./computers/a31rye-config.nix
            ./programs/gaming.nix
            ./programs/keyboard.nix
            ./programs/embedded.nix
            ./programs/solaar.nix
          ];
        };
      };
    };
}
