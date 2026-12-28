# AgentSight (https://github.com/eunomia-bpf/agentsight)
#
# The binary embeds its eBPF loader programs and extracts/execs them at
# runtime. Those helpers are generic glibc ELFs needing libelf + libz, so they
# run through nix-ld; libelf isn't in nix-ld's default library set.
#
# Usage: `agentsight top` (add sudo for eBPF tracing), `agentsight record -- <cmd>`
{ options, pkgs, ... }:

{
  environment.systemPackages = [ (pkgs.callPackage ../pkgs/agentsight.nix { }) ];

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries =
    options.programs.nix-ld.libraries.default ++ [ pkgs.elfutils ];
}
