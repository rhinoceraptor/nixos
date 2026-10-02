# 14" m1 macbook pro
{ config, lib, pkgs, inputs, ... }:

{
  networking.hostName = "m1";
  system.stateVersion = 7;

  home-manager.users.jack.imports = [
    ../../../home/common.nix
    ../../../home/desktop.nix
  ];
}
