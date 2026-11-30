# 16" m2 max macbook pro
{ config, lib, pkgs, inputs, ... }:

{
  networking.hostName = "m2";
  system.stateVersion = 7;

  home-manager.users.jack.imports = [
    ../../../home/common.nix
    ../../../home/desktop.nix
  ];

  homebrew.masApps = {
    "Final Cut Pro" = 424389933;
    "Logic Pro" = 634148309;
    "Motion" = 434290957;
    "Compressor" = 424390742;
    "MainStage" = 634159523;
  };
}
