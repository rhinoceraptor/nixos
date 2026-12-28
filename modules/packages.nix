{ config, lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # editors
    neovim

    # version control
    gh
    git
    git-lfs
    jujutsu
    worktrunk

    # shell utilities
    nushell
    tmux
    tree
    htop
    fastfetch
    rsync
    silver-searcher-ng
    jq
    unzip
    zip
    envsubst
    yt-dlp
    asciinema

    # nix utilities
    nixpkgs-fmt
    statix

    lima
    lima-additional-guestagents

    # CD ripping (secure rip + AccurateRip v1/v2 verify) and burning (cdrdao write rip.cue)
    cyanrip
    cdrdao
    flac

    # toolchains and build tools
    gnumake
    pkg-config
    rustup
    corepack_24
    nodejs_24
    python314
    dotnetCorePackages.sdk_10_0-bin
    uv

    # cloud
    google-cloud-sdk
    opentofu
    jsonnet

    # slop generators
    claude-code
    codex
    antigravity-cli
    cursor-cli
    pi-coding-agent

    # networking
    wget
    dig
    arp-scan

    # docs
    imagemagick
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
  # Linux only packages
    gcc

    usbutils
    nvme-cli
    ldmtool
    parted
    bpftrace
  ];
}
