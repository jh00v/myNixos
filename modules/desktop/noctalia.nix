{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages = {
      myNoctalia = inputs.wrapper-modules.wrappers.noctalia.wrap {
        inherit pkgs;
        settings = import ./_noctalia-settings.nix;
        colors = builtins.fromJSON (builtins.readFile ../../assets/themes/kanagawa-paper.json);
      };

      restart-noctalia = pkgs.writeShellApplication {
        name = "restart-noctalia";
        runtimeInputs = [ pkgs.systemd ];
        text = "systemctl --user restart noctalia.service";
      };

      reset-noctalia = pkgs.writeShellApplication {
        name = "reset-noctalia";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.systemd
        ];
        text = ''
          settings="''${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/settings.toml"
          systemctl --user stop noctalia.service
          trap 'systemctl --user start noctalia.service' EXIT
          if [[ -f "$settings" ]]; then
            backup=$(mktemp -d "$(dirname "$settings")/backup.XXXXXXXX")
            mv "$settings" "$backup/"
            echo "Saved overrides in $backup/settings.toml"
          fi
        '';
      };
    };
  };
}
