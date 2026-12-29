# desktop base
{ pkgs, ... }:

{
  imports = [ ./graphical.nix ];

  # No battery: skip the tmux battery plugin
  home-manager.users.jack.hasBattery = false;


  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = false;
  hardware.nvidia.modesetting.enable = true;
  hardware.nvidia.powerManagement.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    package = pkgs.steam.override {
      extraPkgs = pkgs: with pkgs; [
        adwaita-icon-theme
      ];
    };
  };
}
