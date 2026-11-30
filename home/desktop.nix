# home-manager config for graphical machines
{ config, pkgs, lib, ... }:

let
  weztermConfig = ''
    local wezterm = require "wezterm"
    return {
      font_size = 11.0,
      color_scheme = "Catppuccin Mocha",
      hide_tab_bar_if_only_one_tab = ${if pkgs.stdenv.isDarwin then "false" else "true"},
      window_content_alignment = {
        horizontal = 'Center',
        vertical = 'Bottom',
      },
      keys = {
        { key = "F11", action = wezterm.action.ToggleFullScreen },
      },
      ${lib.optionalString pkgs.stdenv.isDarwin ''
        -- macOS wezterm tweaks
        window_decorations = "INTEGRATED_BUTTONS|RESIZE",
        window_frame = {
          active_titlebar_bg = "#11111b",
          inactive_titlebar_bg = "#11111b",
        },
      ''}
    }
  '';
in
{
  # On Linux, WezTerm comes straight from nixpkgs, like everything else.
  programs.wezterm = lib.mkIf pkgs.stdenv.isLinux {
    enable = true;
    enableZshIntegration = true;
    extraConfig = weztermConfig;
  };

  # On macOS, WezTerm comes from the Homebrew cask
  xdg.configFile."wezterm/wezterm.lua" = lib.mkIf pkgs.stdenv.isDarwin {
    text = weztermConfig;
  };

  # Linux-only tweak to fix chromium issue
  xdg.desktopEntries."chromium-browser" = lib.mkIf pkgs.stdenv.isLinux {
    name = "Chromium";
    exec = "chromium %U";
    icon = "chromium";
    categories = [ "Network" "WebBrowser" ];
  };
}
