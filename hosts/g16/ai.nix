# Local LLM inference: llama.cpp server with CUDA on the RTX 4070 SUPER (12 GB)
#
# Model: Qwen3.8-27B (dense, hybrid Gated DeltaNet), unsloth UD-IQ4_XS quant (14.3 GB).
# Picked for coding (SWE-bench Verified 77.8%, Terminal Bench 2.1 in pi 73.0%) while
# leaving room for the desktop: --fit splits layers between GPU and CPU automatically,
# keeping `fit-target` MiB of VRAM free (~6 GB of the model ends up in system RAM).
#
# The model file must live under /var/lib/llama-cpp (the service uses DynamicUser +
# ProtectHome, so it cannot read /home). One-time setup:
#   sudo mkdir -p /var/lib/llama-cpp/models
#   sudo curl -L -o /var/lib/llama-cpp/models/Qwen3.8-27B-UD-IQ4_XS.gguf \
#     https://huggingface.co/unsloth/Qwen3.8-27B-GGUF/resolve/main/Qwen3.8-27B-UD-IQ4_XS.gguf
#   sudo chmod 644 /var/lib/llama-cpp/models/*.gguf
#   sudo systemctl restart llama-cpp
#
# Web UI + OpenAI-compatible API: http://127.0.0.1:8080 (/v1/chat/completions)
{ pkgs, ... }:

{
  # Prebuilt CUDA packages; without this llama-cpp + CUDA compiles from source.
  # Key from https://wiki.nixos.org/wiki/CUDA (verified against the cache's signatures).
  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  services.llama-cpp = {
    enable = true;
    package = pkgs.llama-cpp.override { cudaSupport = true; };
    settings = {
      model = "/var/lib/llama-cpp/models/Qwen3.8-27B-UD-IQ4_XS.gguf";
      alias = "qwen3.8-27b"; # model id reported on /v1/models (used by pi below)
      # No n-gpu-layers: --fit (on by default) offloads as many layers as fit while
      # leaving this much VRAM free for gnome-shell/browsers (~2 GB in normal use).
      fit-target = 3072; # MiB
      flash-attn = "on";
      ctx-size = 32768; # -c
      # Qwen's recommended sampling for thinking mode (server defaults; requests may override)
      temp = 1.0;
      top-p = 0.95;
      top-k = 20;
      min-p = 0.0;
      # host = "127.0.0.1"; port = 8080;  (module defaults; local-only, firewall stays closed)
    };
  };

  # Expose the server to pi as a model (~/.pi/agent/models.json). Select with /model.
  # Uses a custom provider id: pi's built-in "llama.cpp" provider expects router mode
  # (`llama serve` without -m), while this is a single-model llama-server.
  home-manager.users.jack.programs.pi-coding-agent.models = {
    providers.llama-server = {
      baseUrl = "http://127.0.0.1:8080/v1";
      api = "openai-completions";
      apiKey = "none"; # dummy; server has no --api-key
      models = [{
        id = "qwen3.8-27b";
        name = "Qwen3.8 27B (local)";
        reasoning = true;
        # Qwen thinking via chat_template_kwargs.enable_thinking / preserve_thinking
        compat.thinkingFormat = "qwen-chat-template";
        contextWindow = 32768; # must match ctx-size above
        maxTokens = 8192;
        cost = { input = 0; output = 0; cacheRead = 0; cacheWrite = 0; };
      }];
    };
  };
}
