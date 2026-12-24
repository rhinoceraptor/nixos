# home-manager config for graphical machines
{ config, pkgs, lib, ... }:

{
  programs.ghostty = {
    enable = true;
    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
    # Ghostty's zsh integration breaks pure's multiline prompt, disable it
    enableZshIntegration = false;
    settings = {
      theme = "Catppuccin Mocha";
      shell-integration = "none";
      font-family = "BlexMono Nerd Font";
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
