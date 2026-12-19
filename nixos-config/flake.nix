{
  description = "cactoz — NixOS (nixos-unstable) + home-manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # SDDM / Quickshell lockscreen themes (The Last of Us theme lives here).
    qylock = {
      url = "github:Darkkal44/qylock";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Helium browser (repackaged official Linux release).
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # OpenDeck (Stream Deck software). No follows: its hashes are pinned to its
    # own nixpkgs, mixing nixpkgs versions breaks the build.
    opendeck-nix.url = "github:Kitt3120/opendeck-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      qylock,
      helium,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      username = "cactoz";
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs username; };

        modules = [
          ./hosts/nixos

          qylock.nixosModules.default
          home-manager.nixosModules.home-manager

          {
            nixpkgs.overlays = [
              helium.overlays.default
              (final: prev: {
                bgrep = final.callPackage ./pkgs/bgrep.nix { };
                bfd = final.callPackage ./pkgs/bfd.nix { };
              })
            ];

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              users.${username} = import ./home/cactoz;
            };
          }
        ];
      };

      # Handy for updating the prebuilt Blood binaries:
      #   nix build .#bgrep .#bfd
      packages.${system} = {
        bgrep = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/bgrep.nix { };
        bfd = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/bfd.nix { };
        helium = helium.packages.${system}.default;
        default = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/bgrep.nix { };
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}
