{ lib, ... }:

{
  options.hasBattery = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Whether this host has a battery; enables the tmux battery plugin.";
  };
}
