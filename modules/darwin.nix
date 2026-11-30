{ config, lib, pkgs, ... }:

{
  imports = [ ./packages.nix ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;
  system.primaryUser = "jack";
  users.users.jack.home = "/Users/jack";
  programs.zsh.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  services.tailscale.enable = true;

  programs._1password.enable = true;

  homebrew = {
    enable = true;
    casks = [
      "1password"
      "easy-move+resize"
      "firefox"
      "keyboardcleantool"
      "middleclick"
      "obsidian"
      "spotify"
      "autodesk-fusion"
      "wezterm@nightly"
    ];
    masApps = {
      "Soulver 4" = 1508732804;
      "Adobe Lightroom" = 1451544217;
    };
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Switch to "zap" once this list has been confirmed to cover manually installed homebrew
      cleanup = "none";
    };
  };

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };
  system.defaults.NSGlobalDomain."com.apple.keyboard.fnState" = true;

  system.defaults.NSGlobalDomain.ApplePressAndHoldEnabled = false;
  system.defaults.NSGlobalDomain.InitialKeyRepeat = 15;
  system.defaults.NSGlobalDomain.KeyRepeat = 2;

  system.defaults.CustomUserPreferences."art.ginzburg.MiddleClick" = {
    fingers = 3;
    allowMoreFingers = false;
  };
  launchd.user.agents.middleclick.serviceConfig = {
    ProgramArguments = [ "/usr/bin/open" "-a" "/Applications/MiddleClick.app" ];
    RunAtLoad = true;
  };

  environment.systemPackages = with pkgs; [
    colima
    docker
  ];
  launchd.user.agents.colima.serviceConfig = {
    ProgramArguments = [ "${pkgs.colima}/bin/colima" "start" "--foreground" ];
    EnvironmentVariables.PATH = "${pkgs.docker}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
    RunAtLoad = true;
    KeepAlive = true;
    StandardOutPath = "/Users/jack/Library/Logs/colima.log";
    StandardErrorPath = "/Users/jack/Library/Logs/colima.log";
  };

  launchd.user.agents.easy-move-resize.serviceConfig = {
    ProgramArguments = [ "/usr/bin/open" "-a" "/Applications/Easy Move+Resize.app" ];
    RunAtLoad = true;
  };
}
