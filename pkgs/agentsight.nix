# AgentSight: eBPF-based observability for AI agents (not in nixpkgs).
# Packages the upstream prebuilt release binary.
#
# Bump: change `version`, then refresh hashes with
#   nix store prefetch-file https://github.com/eunomia-bpf/agentsight/releases/download/v<ver>/agentsight-<arch>
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  version = "1.0.36";
  sources = {
    x86_64-linux = {
      asset = "agentsight-x86_64";
      hash = "sha256-1QH1YmrDwTLnBxUzzImR4NB694VUorRtDm2Qf+1cgx4=";
    };
    aarch64-linux = {
      asset = "agentsight-aarch64";
      hash = "sha256-leDIU0lNnL+2onbs05jxuGTleE/mDh8ivlAOIAmivt4=";
    };
  };
  src = sources.${stdenv.hostPlatform.system}
    or (throw "agentsight: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "agentsight";
  inherit version;

  src = fetchurl {
    url = "https://github.com/eunomia-bpf/agentsight/releases/download/v${version}/${src.asset}";
    inherit (src) hash;
  };

  dontUnpack = true;
  # Stripping would corrupt the eBPF helper programs embedded in the binary.
  dontStrip = true;

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ]; # libgcc_s

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/agentsight
    runHook postInstall
  '';

  meta = {
    description = "System-wide AI agent profiling and monitoring with eBPF";
    homepage = "https://github.com/eunomia-bpf/agentsight";
    license = lib.licenses.mit;
    mainProgram = "agentsight";
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
