# Jack's NixOS Configs

### Hosts

| Host | Role | Notes |
|-------|-----------|-------|
| `x13` | laptop | ZFS on LUKS, TPM enabled, secure-boot (lanzaboote) imported but not yet turned on |
| `m1` (NixOS) | laptop | M1 MacBook Pro, bare-metal Asahi Linux — `nixosConfigurations.m1` |
| `m1` (macOS) | — | Same MacBook's macOS install via nix-darwin — `darwinConfigurations.m1`, from `hosts/darwin/m1` |
| `m2` (macOS) | — | A second, separate Mac — `darwinConfigurations.m2`, from `hosts/darwin/m2`. Same base as `m1` plus Apple's Pro Apps (Final Cut Pro, Logic Pro, Motion, Compressor, MainStage) via `masApps` |
| `g16` | desktop | Asus Strix G16CHR |
| `z270` | desktop + services | Asus Z270I |
| `tank` | server | stub |

## Prerequisites

- Nix with flakes enabled (`experimental-features = nix-command flakes`).
- For identity setup: the [1Password desktop app](https://1password.com) with CLI integration turned on (see below) — not required just to build, only to get a working git/SSH identity.

## Usage

Rebuild a host:

```sh
sudo nixos-rebuild switch --flake /etc/nixos#x13
```

(substitute `g16`, `z270` `m1`, etc.)

On a Mac, from this checkout (the `update` zsh alias does the same):

```sh
sudo darwin-rebuild switch --flake ~/git/nixos
```

`darwin-rebuild` picks `darwinConfigurations.<LocalHostName>` automatically.

### First-time nix-darwin bootstrap on a Mac

1. Install Nix (the upstream installer is fine; nix-darwin manages `nix.conf` from then on).
2. nix-darwin refuses to overwrite shell files the Nix installer edited, so move them aside:
   `sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin` (same for `/etc/bashrc`).
3. `sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/nix-darwin-26.05#darwin-rebuild -- switch --flake ~/git/nixos`
4. Open a new terminal; `darwin-rebuild` is on PATH from then on.

### GUI apps on macOS: Homebrew casks, not nixpkgs

CLI tools (`modules/packages.nix`) come straight from nixpkgs on every host, Mac or Linux. GUI apps on macOS are different: `modules/darwin.nix` turns on `homebrew.enable` and nix-darwin installs Homebrew itself (via `nix-homebrew`, pinned in `flake.nix` — not assumed to already be on the machine) and runs it declaratively from a `casks`/`masApps` list, same idea as `environment.systemPackages`. This is deliberate, not a stopgap — apps like 1Password or Spotify expect to self-update, and some need macOS permissions (Accessibility, Input Monitoring) tied to a stable `/Applications` path, both of which a read-only nixpkgs-installed copy fights.

- First switch on a fresh Mac installs Homebrew itself — `brew` doesn't need to already be there.
- `masApps` entries (Mac App Store only — no cask exists) run through `mas`, using whichever Apple ID is signed into the App Store on that machine. They only succeed if that Apple ID already owns the app.
- `onActivation.cleanup` is `"none"` for now, so nothing gets removed automatically. Once a host's cask/masApps list is confirmed to cover everything, flip it to `"zap"` (see the comment in `modules/darwin.nix`) so Homebrew stays fully in sync with the list — until then it's one-way.
- Per-host extras (like `m2`'s Pro Apps) just add to the shared lists in `modules/darwin.nix` from `hosts/darwin/<name>/default.nix`, the same way `hosts/m1` layers `vesktop` on top of `modules/common.nix`'s `environment.systemPackages` — NixOS/nix-darwin concatenate list-typed options and merge attrset-typed options across modules, no need to repeat the shared list.
- Ghostty is a cask too, on macOS — a nixpkgs/home-manager install lands under `/nix`, a separate volume Spotlight doesn't index, so it was invisible to Spotlight/Launchpad search. `home/desktop.nix` sets `programs.ghostty.package = null` there so home-manager only writes the config.

Check what a host would build without switching:

```sh
nixos-rebuild build --flake /etc/nixos#x13
```

### Adding a new host

1. `mkdir hosts/<name>`, copy a `hardware-configuration.nix` from the real machine (`nixos-generate-config`).
2. Write `hosts/<name>/default.nix`: import the hardware config, a role from `modules/roles/`, and `modules/zfs.nix` if it uses ZFS (with a unique `networking.hostId`). Set `networking.hostName` and `system.stateVersion`.
3. Add `home-manager.users.jack.imports = [ ../../home/common.nix ]` (plus `../../home/desktop.nix` if it's graphical).
4. Add it to `nixosConfigurations` in `flake.nix`.

### Tailnet services

Hosts that import `modules/tailnet-services.nix` publish each web service as its own Tailscale node via [tsnsrv](https://github.com/boinkor-net/tsnsrv), so every service gets its own MagicDNS name and HTTPS cert (`https://jellyfin.<tailnet>.ts.net`). Adding one is a line next to the service:

```nix
services.tsnsrv.services.<name>.toURL = "http://127.0.0.1:<port>";
```

The module's header comment covers the one-time tailnet setup (tag, ACL, OAuth client, auth key file). z270's services are in `hosts/z270/services.nix`.

## Identities (SSH keys, git email) — kept out of this repo

This repo is public, so no email addresses, public keys, or org names live in it. Instead, `home/identities.nix` + `home/scripts/generate-identities.sh` regenerate all of that at every `home-manager`/`nixos-rebuild switch`, pulling the actual values live from 1Password.

### One-time setup

1. In the 1Password desktop app: **Settings → Developer → "Integrate with 1Password CLI"**, and make sure the app is unlocked. (This fleet authenticates `op` via the desktop app's socket, *not* `op signin` — a plain `op signin` session is scoped to one shell process and won't be visible to the activation script.)
2. For each identity, the 1Password item (an SSH Key item works well) needs two fields: one labeled `public key` (1Password's standard SSH-key field) and one labeled `email` (a custom field you add).
3. Copy `home/identities.example.json` to `~/.config/nixos-identities.json` (outside this repo, never tracked) and fill in your real 1Password item names:

   ```json
   {
     "sshKeys": [
       { "1passwordName": "Personal GitHub", "default": true },
       { "1passwordName": "Some Employer", "default": false, "path": "~/git/work", "alias": "github-work", "githubOrgs": ["some-employer-org"] }
     ]
   }
   ```

   - `default: true` → becomes the global git identity and the `Host github.com` SSH key. Exactly one entry should be `default`.
   - `path` (required for non-default entries) → a `gitdir:` prefix; repos under it commit as that identity.
   - `alias` (optional, defaults to a slug of the name) → the SSH `Host` alias, e.g. clone as `git@github-work:org/repo.git` to force that key.
   - `githubOrgs` (optional) → auto-rewrites `git@github.com:org/...` to use that alias, so normal-looking clone URLs still pick up the right key.

4. `sudo nixos-rebuild switch --flake /etc/nixos#<host>`.

## Cross-OS notes

The same `home/common.nix` and `home/desktop.nix` run on NixOS and macOS; the differences are switched on `pkgs.stdenv.isDarwin`/`isLinux` in place (home directory, the 1Password SSH agent socket path, the `update` alias, Linux-only packages and `.desktop` entries). On macOS, `op` comes from nix-darwin's `programs._1password` at `/usr/local/bin/op` (the only location the 1Password app's CLI integration accepts). The 1Password app itself is installed outside Nix.

System packages shared by both live in `modules/packages.nix`; anything that's Linux-only (disk/hardware tools, `gcc`, which would shadow Xcode's) is gated there. Things that don't carry over to macOS at all: docker, wireshark, the GNOME/graphical role.
