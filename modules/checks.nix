{
  perSystem = { pkgs, self', ... }: {
    checks = {
      inherit (self'.packages) reset-noctalia restart-noctalia;
      local-agent =
        let
          checkAgent = name: ''
            ${self'.packages.${name}}/bin/${name} --help
            if ${self'.packages.${name}}/bin/${name} start 2>error; then
              exit 1
            fi
            grep -F '${name} fetch' error
          '';
        in
        pkgs.runCommand "local-agent-checks" { } ''
          export HOME="$TMPDIR"
          ${self'.packages.strata}/bin/strata --version
          ${checkAgent "qwen-code"}
          ${checkAgent "dory"}
          touch "$out"
        '';
      desktop = pkgs.runCommand "desktop-checks" { } ''
        export HOME="$TMPDIR"
        ${self'.packages.myNiri}/bin/niri validate
        ${pkgs.zsh}/bin/zsh -n ${./features/p10k.zsh}
        ${pkgs.python3}/bin/python3 ${../tests/desktop.py} \
          ${./desktop/niri-refresh.py} \
          ${self'.packages.myNoctalia}/noctalia/settings.toml \
          ${self'.packages.myHyprland}/Hyprland-user.lua \
          ${self'.packages.myFastfetch}/fastfetch-settings.json
        touch "$out"
      '';
    };
  };
}
