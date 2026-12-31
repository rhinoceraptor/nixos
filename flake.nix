{
  description = "NixOS + nix-darwin fleet (x13, g16, z270, tank, m1, and m1 under macOS)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
      # lanzaboote's pinned rust-overlay uses deprecated stdenv.isLinux/isDarwin
      inputs.rust-overlay.follows = "rust-overlay";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-apple-silicon.url = "github:nix-community/nixos-apple-silicon/main";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # Tracks the newest GitHub release. The URL is mutable, so if a build hits a
    # hash mismatch here, run `nix flake update solidcraft`.
    solidcraft = {
      url = "file+https://github.com/tangency-labs/solidcraft/releases/latest/download/solidcraft-linux-x86_64.flatpak";
      flake = false;
    };
    tsnsrv.url = "github:boinkor-net/tsnsrv";
  };

  outputs = inputs@{ self, nixpkgs, nixpkgs-unstable, lanzaboote, home-manager, nixos-apple-silicon, nix-darwin, nix-homebrew, homebrew-core, homebrew-cask, ... }:
    let
      # Pull agent packages from unstable
      unstableOverlay = final: prev:
        let
          pkgsUnstable = import nixpkgs-unstable {
            system = prev.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          };
        in
        {
          inherit (pkgsUnstable) claude-code codex antigravity-cli cursor-cli pi-coding-agent;
        };

      mkHost = hostname: { system ? "x86_64-linux", extraModules ? [ ] }: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.overlays = [ unstableOverlay ]; }
          ./modules/common.nix
          ./hosts/${hostname}
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
        ] ++ extraModules;
      };

      mkDarwinHost = hostname: { system ? "aarch64-darwin" }: nix-darwin.lib.darwinSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          { nixpkgs.overlays = [ unstableOverlay ]; }
          ./modules/darwin.nix
          ./hosts/darwin/${hostname}
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
          }
          nix-homebrew.darwinModules.nix-homebrew
          {
            nix-homebrew = {
              enable = true;
              user = "jack";
              enableRosetta = system == "aarch64-darwin";
              taps = {
                "homebrew/homebrew-core" = homebrew-core;
                "homebrew/homebrew-cask" = homebrew-cask;
              };
              mutableTaps = false;
            };
          }
          ({ config, ... }: {
            homebrew.taps = builtins.attrNames config.nix-homebrew.taps;
          })
        ];
      };
    in
    {
      nixosConfigurations = {
        x13 = mkHost "x13" { };
        g16 = mkHost "g16" { };
        z270 = mkHost "z270" { };
        tank = mkHost "tank" { };

        # m1 macbook pro, Asahi Linux
        m1 = mkHost "m1" {
          system = "aarch64-linux";
          extraModules = [
            nixos-apple-silicon.nixosModules.default
            { nixpkgs.overlays = [ nixos-apple-silicon.overlays.default ]; }
          ];
        };
      };

      darwinConfigurations = {
        # m1 macbook pro MacOS
        m1 = mkDarwinHost "m1" { };

        # m2 max macbook pro MacOS
        m2 = mkDarwinHost "m2" { };
      };
    };
}
