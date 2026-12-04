{ config, lib, pkgs, ... }:

{
  imports = [ ./packages.nix ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;

  services.xserver.xkb = {
    layout = "us";
    options = "ctrl:nocaps";
  };
  console.useXkbConfig = true;

  hardware.enableRedistributableFirmware = true;
  services.fwupd.enable = true;

  hardware.bluetooth.enable = true;

  programs.wireshark.enable = true;

  users.defaultUserShell = pkgs.zsh;
  programs.zsh.enable = true;

  nixpkgs.config.allowUnfree = true;

  services.openssh.enable = true;
  services.tailscale.enable = true;

  virtualisation.docker.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  users.users.jack = {
    isNormalUser = true;
    extraGroups = [ "input" "wheel" "docker" "networkmanager" "video" "cdrom" "dialout" "wireshark" ];
  };
}
