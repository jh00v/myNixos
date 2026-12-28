{
  perSystem = { pkgs, self', ... }: {
    checks = {
      inherit (self'.packages) reset-noctalia restart-noctalia;
      local-agent = pkgs.runCommand "local-agent-checks" { } ''
        export HOME="$TMPDIR"
        ${self'.packages.strata}/bin/strata --version
        ${self'.packages.qwen-code}/bin/qwen-code --help
        if ${self'.packages.qwen-code}/bin/qwen-code start 2>error; then
          exit 1
        fi
        grep -F 'qwen-code fetch' error
        touch "$out"
      '';
      desktop = pkgs.runCommand "desktop-checks" { } ''
        export HOME="$TMPDIR"
        ${self'.packages.myNiri}/bin/niri validate
        ${pkgs.zsh}/bin/zsh -n ${./features/p10k.zsh}
        ${pkgs.python3}/bin/python3 ${../tests/desktop.py} ${./desktop/niri-refresh.py} ${self'.packages.myNoctalia}/noctalia/settings.toml
        touch "$out"
      '';
    };
  };
}
