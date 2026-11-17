# z270: Asus ROG Strix Z270I, i7-7700K, RTX 2070.
# Full desktop plus always-on host for tailnet services (see ./services.nix).
{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./services.nix
    ../../modules/zfs.nix
    ../../modules/roles/desktop.nix
  ];

  networking.hostName = "z270";
  networking.hostId = "815a6b32";
  time.timeZone = "America/Detroit";
  system.stateVersion = "26.05";

  hardware.cpu.intel.updateMicrocode = true;

  zramSwap.enable = true;

  # This host is also a server
  services.displayManager.gdm.autoSuspend = false;
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  boot.enableContainers = true;

  home-manager.users.jack.imports = [
    ../../home/common.nix
    ../../home/desktop.nix
  ];
}
