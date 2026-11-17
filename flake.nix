{
  description = "NixOS fleet";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Deliberately NOT `inputs.nixpkgs.follows = "nixpkgs"` here: this tracks
    # a specific nixos-unstable revision tightly coupled to its Asahi kernel
    # patches/firmware, and pinning it to our nixos-26.05 risks a kernel that
    # doesn't build or doesn't match the firmware the Asahi installer laid
    # down on the machine's boot partition.
    nixos-apple-silicon.url = "github:nix-community/nixos-apple-silicon/main";
    # Declarative Flatpak management (g16).
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    # One Tailscale node (and MagicDNS name) per hosted service (z270).
    # Not following our nixpkgs: it builds with a Go toolchain from its own.
    tsnsrv.url = "github:boinkor-net/tsnsrv";
  };

  outputs = inputs@{ self, nixpkgs, nixpkgs-unstable, lanzaboote, home-manager, nixos-apple-silicon, ... }:
    let
      # nixpkgs-unstable packages
      unstableOverlay = final: prev:
        let
          pkgsUnstable = import nixpkgs-unstable {
            system = prev.stdenv.hostPlatform.system;
            config.allowUnfree = true;
          };
        in
        {
          inherit (pkgsUnstable) claude-code codex antigravity-cli cursor-cli;
        };

      # Each host is `./hosts/<name>` (which imports the roles it needs) plus
      # the universal common module and home-manager wiring. `system` and
      # `extraModules` only need overriding for non-x86_64-linux hosts (m1).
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
    in
    {
      nixosConfigurations = {
        x13 = mkHost "x13" { };
        g16 = mkHost "g16" { };
        z270 = mkHost "z270" { };
        tank = mkHost "tank" { };

        # MacBook Pro (M1), bare-metal Asahi Linux. See hosts/m1/default.nix.
        m1 = mkHost "m1" {
          system = "aarch64-linux";
          extraModules = [
            nixos-apple-silicon.nixosModules.default
            # Provides the Apple Silicon firmware/GPU/kernel packages (e.g.
            # pkgs.avd-fw) the module above references.
            { nixpkgs.overlays = [ nixos-apple-silicon.overlays.default ]; }
          ];
        };
      };
    };
}
