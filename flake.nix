{
  description = "claytonjy's home-manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      mkHome =
        {
          system,
          username,
          homeDirectory,
          extraModules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          modules = [
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
            }
            ./home.nix
          ]
          ++ extraModules;
        };
      # Capability modules compose the common base for each concrete profile.
      profileModules = {
        gui = [ ./profiles/gui.nix ];
        linuxGui = [ ./profiles/linux-gui.nix ];
        darwinGui = [ ./profiles/darwin-gui.nix ];
      };
      homeConfigurations = {
        "linux-laptop" = mkHome {
          system = "x86_64-linux";
          username = "claytonjy";
          homeDirectory = "/home/claytonjy";
          extraModules = profileModules.gui ++ profileModules.linuxGui;
        };

        # Placeholder account values; edit for the actual macOS account before first use.
        "macbook" = mkHome {
          system = "aarch64-darwin";
          username = "claytonjy";
          homeDirectory = "/Users/claytonjy";
          extraModules = profileModules.gui ++ profileModules.darwinGui;
        };

        # Placeholder account values; edit for the target VM account before first use.
        "linux-vm" = mkHome {
          system = "x86_64-linux";
          username = "claytonjy";
          homeDirectory = "/home/claytonjy";
        };
      };
    in
    {
      inherit homeConfigurations;

      checks = {
        "x86_64-linux" = {
          linux-laptop = homeConfigurations."linux-laptop".activationPackage;
          linux-vm = homeConfigurations."linux-vm".activationPackage;
          codex-daemon =
            homeConfigurations."linux-laptop".config.programs.codex.package.tests.app-server-daemon;
          codex-rules = import ./codex/check.nix homeConfigurations."linux-vm";
        };

        "aarch64-darwin" = {
          macbook = homeConfigurations.macbook.activationPackage;
          codex-rules = import ./codex/check.nix homeConfigurations.macbook;
        };
      };

      apps = forAllSystems (system: {
        home-manager = {
          type = "app";
          program = "${home-manager.packages.${system}.home-manager}/bin/home-manager";
        };
      });

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
