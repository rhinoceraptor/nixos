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

  system.defaults.universalaccess.reduceMotion = true;
  system.defaults.dock.expose-animation-duration = 0.1;
  system.defaults.NSGlobalDomain.NSAutomaticWindowAnimationsEnabled = false;
  system.defaults.NSGlobalDomain.NSWindowResizeTime = 0.001;

  system.activationScripts.postActivation.text =
    let
      hotkey = ascii: keycode: ''"<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>${toString ascii}</integer><integer>${toString keycode}</integer><integer>1310720</integer></array><key>type</key><string>standard</string></dict></dict>"'';
      user = config.system.primaryUser;
    in
    ''
      echo "configuring space-switching hotkeys..." >&2
      sudo -u ${user} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 79 ${hotkey 104 4}
      sudo -u ${user} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 81 ${hotkey 108 37}
      launchctl asuser "$(id -u ${user})" sudo -u ${user} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';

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
