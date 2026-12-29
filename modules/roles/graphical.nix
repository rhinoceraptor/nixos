# shared graphical base
{ config, lib, pkgs, ... }:

{
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Realtime scheduling for audio: rtkit for PipeWire, @audio limits for JACK clients
  security.rtkit.enable = true;
  users.users.jack.extraGroups = [ "audio" "ubertooth" "plugdev" ];
  security.pam.loginLimits = [
    { domain = "@audio"; item = "rtprio"; type = "-"; value = "95"; }
    { domain = "@audio"; item = "memlock"; type = "-"; value = "unlimited"; }
  ];

  # Let plugin hosts (Carla, Reaper, Ardour) find Nix-installed plugins in every profile
  environment.profileRelativeSessionVariables = {
    LV2_PATH = [ "/lib/lv2" ];
    VST3_PATH = [ "/lib/vst3" ];
    CLAP_PATH = [ "/lib/clap" ];
    VST_PATH = [ "/lib/vst" ];
    LADSPA_PATH = [ "/lib/ladspa" ];
    DSSI_PATH = [ "/lib/dssi" ];
  };

  services.printing.enable = true;

  # Some apps (e.g. Element) ignore SIGTERM, stalling logout/shutdown for the
  # default 90s before systemd SIGKILLs them.
  systemd.user.settings.Manager.DefaultTimeoutStopSec = "10s";

  programs.firefox.enable = true;
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "jack" ];
  };

  programs.dconf.profiles.user.databases = [
    {
      lockAll = true;
      settings = {
        "org/gnome/desktop/input-sources" = {
          xkb-options = [ "ctrl:nocaps" ];
        };
        "org/gnome/desktop/peripherals/mouse" = {
          natural-scroll = true;
        };
        "org/gnome/desktop/wm/keybindings" = {
          switch-to-workspace-left = [ "<Super><Control>h" "<Super><Control>Left" ];
          switch-to-workspace-right = [ "<Super><Control>l" "<Super><Control>Right" ];
        };
        "org/gnome/desktop/wm/preferences" = {
          resize-with-right-button = true;
          button-layout = "appmenu:minimize,maximize,close";
        };
        "org/gnome/shell/app-switcher" = {
          current-workspace-only = true;
        };
        "org/gnome/shell/window-switcher" = {
          current-workspace-only = true;
        };
      };
    }
  ];

  fonts.packages = with pkgs; [
    libertine
    nerd-fonts.blex-mono
  ];

  environment.systemPackages = with pkgs; [
    # Boot packages
    sbctl
    tpm2-tools
    cryptsetup

    # Terminal emulator
    ghostty

    # Web browsers
    chromium
    google-chrome

    # Communication
    signal-desktop
    element-desktop

    # Media
    vlc
    ffmpeg-full
    obs-studio
    reaper
    gnome-sound-recorder
    spotify-player

    # Guitar modeling
    pipewire.jack
    carla
    neural-amp-modeler-lv2
    lsp-plugins
    guitarix

    # Graphics & design
    gimp
    krita
    inkscape
    darktable

    # Editors
    sublime4

    # Productivity & notes
    obsidian
    bruno

    # Theming
    catppuccin

    # GNOME
    gnome-tweaks
    gnomeExtensions.appindicator
    gnomeExtensions.dash-to-dock
    gnomeExtensions.emoji-copy
    gnomeExtensions.gtk4-desktop-icons-ng-ding
    gnomeExtensions.window-calls-extended

    # Desktop utils
    wl-clipboard
    wl-color-picker
    desktop-file-utils
    gparted

    # Embedded tools
    esptool
    ubertooth
    hackrf
    gqrx
    gnuradio
    can-utils
    python312Packages.rfcat
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
    # No Linux aarch64 build upstream.
    slack
    discord
    zoom-us
    spotify
  ];

  # Embedded system setup
  users.groups.ubertooth = {};
  services.udev.packages = [ pkgs.ubertooth pkgs.python312Packages.rfcat pkgs.picotool pkgs.probe-rs-tools ];

  users.groups.plugdev = {};

  programs.nix-ld.enable = true;
}
