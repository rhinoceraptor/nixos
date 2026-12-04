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

    # shell utilities
    tmux
    tree
    htop
    fastfetch
    rsync
    silver-searcher
    jq
    unzip
    zip
    envsubst
    yt-dlp
    asciinema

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
    dotnet-sdk_10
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

    # networking
    wget
    dig
    arp-scan

    # docs
    pandoc
    imagemagick
    tesseract
    ocrmypdf
    (texlive.combine {
      inherit (texlive)
        scheme-small
        moderncv
        fontspec
        enumitem
        xetex;
    })
  ] ++ lib.optionals pkgs.stdenv.isLinux [
  # Linux only packages
    gcc

    usbutils
    nvme-cli
    ldmtool
    parted
    bpftrace

    libreoffice
  ];
}
