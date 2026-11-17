# Services hosted on z270, each published to the tailnet under its own
# MagicDNS name by tsnsrv (see modules/tailnet-services.nix):
#   https://jellyfin.<tailnet>.ts.net
#   https://calibre.<tailnet>.ts.net
#
# Shared data lives under /srv, group `media` (setgid), so jack can manage
# files directly and every service can read them.
{ config, lib, pkgs, ... }:

let
  mediaDir = "/srv/media";
  booksDir = "/srv/books";
in
{
  imports = [ ../../modules/tailnet-services.nix ];

  users.groups.media = { };
  users.users.jack.extraGroups = [ "media" ];

  systemd.tmpfiles.settings."10-srv" = {
    ${mediaDir}.d = { user = "jack"; group = "media"; mode = "2775"; };
    "${mediaDir}/movies".d = { user = "jack"; group = "media"; mode = "2775"; };
    "${mediaDir}/shows".d = { user = "jack"; group = "media"; mode = "2775"; };
    "${mediaDir}/music".d = { user = "jack"; group = "media"; mode = "2775"; };
    ${booksDir}.d = { user = "jack"; group = "media"; mode = "2775"; };
  };

  # --- Jellyfin -------------------------------------------------------------
  # First run: open https://jellyfin.<tailnet>.ts.net, create the admin user,
  # and add libraries pointing at /srv/media/*.
  services.jellyfin = {
    enable = true;
    openFirewall = false;

    # NVENC on the RTX 2070 (Turing): H.264/HEVC encode, H.264/HEVC/VP9 decode.
    # These settings seed encoding.xml on first start only; after that the
    # Jellyfin dashboard owns them unless forceEncodingConfig is set.
    hardwareAcceleration = {
      enable = true;
      type = "nvenc";
      device = "/dev/nvidia0";
    };
    transcoding = {
      enableHardwareEncoding = true;
      hardwareDecodingCodecs = {
        h264 = true;
        hevc = true;
        hevc10bit = true;
        mpeg2 = true;
        vc1 = true;
        vp9 = true;
      };
      hardwareEncodingCodecs.hevc = true;
    };
  };
  users.users.jellyfin.extraGroups = [ "media" "video" "render" ];
  # The module only allows the one `device`; NVENC also needs the control nodes.
  systemd.services.jellyfin.serviceConfig.DeviceAllow = [
    "/dev/nvidiactl rw"
    "/dev/nvidia-modeset rw"
    "/dev/nvidia-uvm rw"
    "/dev/nvidia-uvm-tools rw"
  ];

  services.tsnsrv.services.jellyfin.toURL = "http://127.0.0.1:8096";

  # --- Calibre-web ----------------------------------------------------------
  # Needs an existing Calibre library (a dir containing metadata.db) at
  # ${booksDir}; the service refuses to start without one. Easiest: point
  # the Calibre desktop app at /srv/books once, or rsync a library over.
  # Default login is admin / admin123, change it immediately.
  services.calibre-web = {
    enable = true;
    listen.ip = "127.0.0.1";
    listen.port = 8083;
    options = {
      calibreLibrary = booksDir;
      enableBookUploading = true;
      enableBookConversion = true;
      enableKepubify = true;
      # Optional SSO via tsnsrv's identity headers: create a calibre-web user
      # named after your Tailscale login, then flip this on.
      # reverseProxyAuth = {
      #   enable = true;
      #   header = "X-Tailscale-User-LoginName";
      # };
    };
  };
  users.users.calibre-web.extraGroups = [ "media" ];

  services.tsnsrv.services.calibre.toURL = "http://127.0.0.1:8083";
}
