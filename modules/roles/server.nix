# server base
{ lib, ... }:

{
  services.xserver.enable = lib.mkDefault false;

  # No battery: skip the tmux battery plugin
  home-manager.users.jack.hasBattery = false;
}
