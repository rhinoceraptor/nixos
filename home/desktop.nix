# home-manager config for graphical machines
{ config, pkgs, lib, ... }:

{
  programs.ghostty = {
    enable = true;
    package = if pkgs.stdenv.hostPlatform.isDarwin then null else pkgs.ghostty;
    enableZshIntegration = true;
    settings = {
      theme = "Catppuccin Mocha";
      font-size = 11;
      keybind = [ "f11=toggle_fullscreen" ];
    };
  };

  # Linux-only tweak to fix chromium issue
  xdg.desktopEntries."chromium-browser" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    name = "Chromium";
    exec = "chromium %U";
    icon = "chromium";
    categories = [ "Network" "WebBrowser" ];
  };
}
