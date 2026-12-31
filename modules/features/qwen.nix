{ self, inputs, ... }:
{
  flake.nixosModules.qwen =
    { pkgs, ... }:
    let
      packages = self.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      environment.systemPackages = [
        packages.strata
        packages.qwen-code
      ];
    };

  perSystem =
    {
      pkgs,
      lib,
      self',
      ...
    }:
    let
      engine = pkgs.callPackage ./_strata.nix { };
      llama = pkgs.callPackage ./_llama-vulkan.nix { };
      model = "qwen4-35b-a3b";
    in
    {
      packages = {
        strata = inputs.wrapper-modules.lib.wrapPackage {
          inherit pkgs;
          package = engine;
          binName = "strata";
          env = {
            STRATA_LLAMA_DIR = "${llama}/bin";
            STRATA_HOST = "http://127.0.0.1:11435";
            VK_DRIVER_FILES = "/run/opengl-driver/share/vulkan/icd.d/radeon_icd.x86_64.json";
          };
        };

        qwen-code = pkgs.writeShellApplication {
          name = "qwen-code";
          runtimeInputs = with pkgs; [
            bubblewrap
            ripgrep
            coreutils
            curl
            systemd
          ];
          text = ''
            unit=strata-qwen.service
            dir="$HOME/.local/share/strata/qwen4/UD-Q4_K_M"
            prefix=Qwen4-35B-A3B-UD-Q4_K_M
            first="$dir/$prefix-00001-of-00002.gguf"
            second="$dir/$prefix-00002-of-00002.gguf"
            case "''${1:-}" in
              -h|--help)
                echo 'qwen-code [fetch|start|status|stop] or qwen-code [Codex arguments]'
                echo 'Starts the local Strata engine on demand for ~/myNixOs. Use stop to free GPU memory.'
                exit 0 ;;
              stop) exec systemctl --user stop "$unit" ;;
              status) exec systemctl --user status --no-pager "$unit" ;;
              fetch)
                mkdir -p "$dir"
                cd "$dir"
                base="https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/3260a77d6f04ad2a5b227b1915b6a1d148140fad/UD-Q4_K_M"
                fetch_shard() {
                  local dst="$1" sha="$2"
                  if [[ -f "$dst" ]]; then
                    echo "$sha  $dst" | sha256sum -c -
                  else
                    curl -fL --retry 5 -C - -o "$dst.part" "$base/''${dst##*/}"
                    echo "$sha  $dst.part" | sha256sum -c -
                    mv "$dst.part" "$dst"
                  fi
                }
                fetch_shard "$first" d37d19099ff3c2eebc58c0bea9e0919fb4a1a4697d61e6081660762489b5f433
                fetch_shard "$second" 419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4
                exit 0 ;;
            esac
            if [[ ! -f "$first" || ! -f "$second" ]]; then
              echo "Download and verify both Qwen4 shards with qwen-code fetch." >&2
              exit 1
            fi

            if ! systemctl --user is-active --quiet "$unit"; then
              echo "Loading Qwen4 on the Radeon and CPU…" >&2
              # Reserve VRAM for the compositor, KV cache and compute buffers.
              systemd-run --user --collect --unit="$unit" --service-type=exec \
                --working-directory="$dir" --property=NoNewPrivileges=yes \
                --setenv=OLLAMA_NUM_THREADS=6 --setenv=OLLAMA_UBATCH=256 \
                --setenv=LLAMA_ARG_ALIAS=${model} --setenv=LLAMA_ARG_CACHE_RAM=0 \
                --setenv=LLAMA_ARG_TEMPERATURE=0.6 --setenv=OLLAMA_KEEP_ALIVE=-1 \
                ${lib.getExe self'.packages.strata} serve --listen 127.0.0.1:11435 \
                --backend llamacpp --model "$first" --ctx 32768 --cpu-moe 21 --threads-batch 6 --no-compact
            fi
            ready=false
            for _ in {1..600}; do
              systemctl --user is-active --quiet "$unit" || break
              if curl -fs --max-time 2 http://127.0.0.1:11435/health >/dev/null; then
                # Strata can stay alive after it unloads its compute process.
                if ! curl -fs --max-time 2 http://127.0.0.1:8099/health >/dev/null; then
                  curl -fsS --max-time 610 -X POST http://127.0.0.1:11435/model/load >/dev/null
                fi
                if curl -fs --max-time 3 http://127.0.0.1:8099/health >/dev/null; then
                  ready=true
                fi
                break
              fi
              sleep 1
            done
            if [[ "$ready" != true ]]; then
              journalctl --user -u "$unit" -n 20 --no-pager >&2
              exit 1
            fi
            if [[ "''${1:-}" == start ]]; then exit 0; fi

            # Use the native Responses API of Strata's llama-server for Codex tools.
            export CODEX_HOME="$HOME/.local/state/qwen-code"
            install -d -m 700 "$CODEX_HOME"
            unset OPENAI_API_KEY CODEX_API_KEY OPENAI_BASE_URL
            exec ${lib.getExe pkgs.codex} -C "$HOME/myNixOs" \
              -m ${model} -c 'model_provider="strata"' \
              -c 'model_providers.strata={name="Strata",base_url="http://127.0.0.1:8099/v1",wire_api="responses",requires_openai_auth=false}' \
              -c model_context_window=32768 -c model_auto_compact_token_limit=24000 \
              -c 'model_reasoning_effort="low"' -c 'web_search="disabled"' \
              -c check_for_update_on_startup=false -c analytics.enabled=false \
              --disable apps --disable plugins -s workspace-write -a on-request "$@"
          '';
        };
      };
    };
}
