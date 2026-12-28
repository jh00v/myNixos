{ inputs, ... }: {
  perSystem = { pkgs, lib, self', ... }: {
    packages.myNoctalia = inputs.wrapper-modules.wrappers.noctalia.wrap {
      inherit pkgs;
      settings = import ./_noctalia-settings.nix;
      colors = builtins.fromJSON (builtins.readFile ./kanagawa-paper.json);
    };

    packages.reset-noctalia = pkgs.writeShellApplication {
      name = "reset-noctalia";
      runtimeInputs = [ pkgs.coreutils pkgs.procps ];
      text = ''
        shell=${lib.getExe self'.packages.myNoctalia}
        settings="''${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/settings.toml"
        niri msg version >/dev/null
        mapfile -t pids < <(pgrep -u "$UID" -f '^/nix/store/[^/]+-noctalia-[^/]+/bin/noctalia$' || true)
        if (( ''${#pids[@]} > 1 )); then
          echo "Multiple Noctalia sessions found. Close extra sessions first." >&2
          exit 1
        fi
        if (( ''${#pids[@]} == 1 )); then
          kill -TERM "''${pids[0]}"
          timeout 10 tail --pid="''${pids[0]}" -f /dev/null
        fi
        if [[ -f "$settings" ]]; then
          backup=$(mktemp -d "$(dirname "$settings")/backup.XXXXXXXX")
          mv "$settings" "$backup/"
          echo "Saved overrides in $backup/settings.toml"
        fi
        niri msg action spawn -- "$shell"
      '';
    };
  };
}
