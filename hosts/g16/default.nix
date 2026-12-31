# G16CHR Asus Strix desktop
{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/zfs.nix
    ../../modules/roles/desktop.nix
    # ../../modules/rabbit-agent.nix
    ../../modules/agentsight.nix
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.lanzaboote.nixosModules.lanzaboote
  ];

  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 5;
  };
  environment.systemPackages = [ pkgs.sbctl ];

  networking.hostName = "g16";
  networking.hostId = "7c0ee4ed";
  time.timeZone = "America/Detroit";
  system.stateVersion = "25.05";

  boot.kernelParams = [ "nvidia-drm.fbdev=0" ];
  boot.enableContainers = true;
  systemd.tpm2.enable = true;

  programs.steam.protontricks.enable = true;

  services.flatpak = {
    enable = true;
    remotes = [{
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      } {
      name = "artcraft";
      location = "https://getartcraft.com/artcraft-oci.flatpakrepo";
    }];
    packages = [
      "com.bambulab.BambuStudio"
      "io.scottlabs.reManager"
      "ai.storyteller.gridcraft"
      "ai.storyteller.wordcraft"
      "ai.storyteller.deckcraft"
      "ai.storyteller.soundcraft"
      "ai.storyteller.figcraft"
      "ai.storyteller.designcraft"
      "ai.storyteller.pdfcraft"
      "ai.storyteller.photocraft"
      "ai.storyteller.vectorcraft"
      "ai.storyteller.filmcraft"
      "ai.storyteller.lightcraft"
      # Not on Flathub, tracks GitHub releases via the solidcraft flake input.
      {
        appId = "io.tangencylabs.solidcraft";
        sha256 = inputs.solidcraft.narHash;
        bundle = "${inputs.solidcraft}";
      }
    ];
  };


  home-manager.users.jack.imports = [
    ../../home/common.nix
    ../../home/desktop.nix
  ];
}
