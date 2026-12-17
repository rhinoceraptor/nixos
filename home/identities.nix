{ config, pkgs, lib, ... }:

let
  generateIdentities = pkgs.writeShellApplication {
    name = "generate-identities";
    runtimeInputs = [ pkgs.jq ];
    text = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      export PATH="/usr/local/bin:$PATH"
    '' + builtins.readFile ./scripts/generate-identities.sh;
  };
in
{
  # Also on PATH, to rerun by hand if 1Password wasn't authorized during activation.
  home.packages = [ generateIdentities ];

  programs.ssh.includes = [ "${config.home.homeDirectory}/.ssh/generated-identities.config" ];
  programs.git.includes = [
    { path = "${config.home.homeDirectory}/.config/git/generated-identities.gitconfig"; }
  ];

  home.activation.generateIdentities = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${generateIdentities}/bin/generate-identities
  '';
}
