{ self, inputs, ... }: {

  flake.nixosModules.niri = { pkgs, ... }: {
    imports = [ self.nixosModules.session ];
    programs.niri = {
      enable = true;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.myNiri;
    };
  };

  perSystem =
    {
      pkgs,
      lib,
      self',
      ...
    }:
    let
      colors = (builtins.fromJSON (builtins.readFile ../../assets/themes/kanagawa-paper.json)).dark;
      noctalia = lib.getExe self'.packages.myNoctalia;
      msg =
        args:
        [
          noctalia
          "msg"
        ]
        ++ args;
    in
    {
      packages.myNiri = inputs.wrapper-modules.wrappers.niri.wrap {
        inherit pkgs;
        settings = {
          prefer-no-csd = _: { };

          input = {
            focus-follows-mouse = _: { };
            mouse = {
              accel-profile = "flat";
            };

            keyboard = {
              xkb.layout = "us";
            };
          };

          window-rules = [
            {
              match = _: { props.title = "^(?i:picture[- ]in[- ]picture)$"; };
              open-floating = true;
              default-floating-position = _: {
                props = {
                  x = 24;
                  y = 24;
                  relative-to = "bottom-right";
                };
              };
            }
            {
              match = _: {
                props.app-id = "^(org[.]gnome[.]FileRoller|pavucontrol|org[.]pulseaudio[.]pavucontrol)$";
              };
              open-floating = true;
            }
            {
              draw-border-with-background = false;
            }
          ];

          xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;

          layout = {
            gaps = 4;
            focus-ring.off = _: { };
            border = {
              on = _: { };
              width = 2;
              active-color = colors.mPrimary;
              inactive-color = colors.mOutline;
              urgent-color = colors.mError;
            };
          };

          workspaces = {
            "1" = _: { };
            "2" = _: { };
            "3" = _: { };
            "4" = _: { };
            "5" = _: { };
          };

          binds = {
            "Mod+Return".spawn = lib.getExe self'.packages.myGhostty;
            "Mod+Q".close-window = _: { };
            "Mod+B".spawn = lib.getExe pkgs.firefox;
            "Mod+Space".spawn = msg [
              "panel-toggle"
              "launcher"
            ];
            "Mod+Alt+L".spawn = msg [
              "session"
              "lock"
            ];
            "Mod+Shift+E".spawn = msg [
              "panel-toggle"
              "session"
            ];
            "Mod+N".spawn = msg [
              "panel-toggle"
              "control-center"
              "notifications"
            ];
            "Mod+V".spawn = msg [
              "panel-toggle"
              "clipboard"
            ];

            "Print".screenshot = _: { };
            "Ctrl+Print".screenshot-screen = _: { };
            "Alt+Print".screenshot-window = _: { };

            "XF86AudioPlay".spawn = msg [
              "media"
              "toggle"
            ];
            "XF86AudioNext".spawn = msg [
              "media"
              "next"
            ];
            "XF86AudioPrev".spawn = msg [
              "media"
              "previous"
            ];
            "XF86AudioRaiseVolume".spawn = msg [ "volume-up" ];
            "XF86AudioLowerVolume".spawn = msg [ "volume-down" ];
            "XF86AudioMute".spawn = msg [ "volume-mute" ];
            "XF86MonBrightnessUp".spawn = msg [ "brightness-up" ];
            "XF86MonBrightnessDown".spawn = msg [ "brightness-down" ];

            "Mod+O".toggle-overview = _: { };
            "Mod+F".fullscreen-window = _: { };
            "Mod+C".maximize-column = _: { };

            "Mod+Left".focus-column-left = _: { };
            "Mod+Down".focus-window-down = _: { };
            "Mod+Up".focus-window-up = _: { };
            "Mod+Right".focus-column-right = _: { };
            "Mod+H".focus-column-left = _: { };
            "Mod+J".focus-window-down = _: { };
            "Mod+K".focus-window-up = _: { };
            "Mod+L".focus-column-right = _: { };

            "Mod+Ctrl+Left".move-column-left = _: { };
            "Mod+Ctrl+Down".move-window-down = _: { };
            "Mod+Ctrl+Up".move-window-up = _: { };
            "Mod+Ctrl+Right".move-column-right = _: { };
            "Mod+Ctrl+H".move-column-left = _: { };
            "Mod+Ctrl+J".move-window-down = _: { };
            "Mod+Ctrl+K".move-window-up = _: { };
            "Mod+Ctrl+L".move-column-right = _: { };

            "Mod+Home".focus-column-first = _: { };
            "Mod+End".focus-column-last = _: { };
            "Mod+Ctrl+Home".move-column-to-first = _: { };
            "Mod+Ctrl+End".move-column-to-last = _: { };

            "Mod+Shift+Left".focus-monitor-left = _: { };
            "Mod+Shift+Down".focus-monitor-down = _: { };
            "Mod+Shift+Up".focus-monitor-up = _: { };
            "Mod+Shift+Right".focus-monitor-right = _: { };
            "Mod+Shift+H".focus-monitor-left = _: { };
            "Mod+Shift+J".focus-monitor-down = _: { };
            "Mod+Shift+K".focus-monitor-up = _: { };
            "Mod+Shift+L".focus-monitor-right = _: { };

            "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = _: { };
            "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = _: { };
            "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = _: { };
            "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = _: { };
            "Mod+Shift+Ctrl+H".move-column-to-monitor-left = _: { };
            "Mod+Shift+Ctrl+J".move-column-to-monitor-down = _: { };
            "Mod+Shift+Ctrl+K".move-column-to-monitor-up = _: { };
            "Mod+Shift+Ctrl+L".move-column-to-monitor-right = _: { };

            "Mod+Page_Down".focus-workspace-down = _: { };
            "Mod+Page_Up".focus-workspace-up = _: { };
            "Mod+U".focus-workspace-down = _: { };
            "Mod+I".focus-workspace-up = _: { };
            "Mod+Ctrl+Page_Down".move-column-to-workspace-down = _: { };
            "Mod+Ctrl+Page_Up".move-column-to-workspace-up = _: { };
            "Mod+Ctrl+U".move-column-to-workspace-down = _: { };
            "Mod+Ctrl+I".move-column-to-workspace-up = _: { };
            "Mod+Shift+Page_Down".move-workspace-down = _: { };
            "Mod+Shift+Page_Up".move-workspace-up = _: { };
            "Mod+Shift+U".move-workspace-down = _: { };
            "Mod+Shift+I".move-workspace-up = _: { };
            "Mod+Tab".focus-workspace-previous = _: { };

            "Mod+1".focus-workspace = "1";
            "Mod+2".focus-workspace = "2";
            "Mod+3".focus-workspace = "3";
            "Mod+4".focus-workspace = "4";
            "Mod+5".focus-workspace = "5";

            "Mod+Ctrl+1".move-column-to-workspace = "1";
            "Mod+Ctrl+2".move-column-to-workspace = "2";
            "Mod+Ctrl+3".move-column-to-workspace = "3";
            "Mod+Ctrl+4".move-column-to-workspace = "4";
            "Mod+Ctrl+5".move-column-to-workspace = "5";

            "Mod+WheelScrollDown" = _: {
              props.cooldown-ms = 150;
              content.focus-workspace-down = _: { };
            };
            "Mod+WheelScrollUp" = _: {
              props.cooldown-ms = 150;
              content.focus-workspace-up = _: { };
            };
            "Mod+Ctrl+WheelScrollDown" = _: {
              props.cooldown-ms = 150;
              content.move-column-to-workspace-down = _: { };
            };
            "Mod+Ctrl+WheelScrollUp" = _: {
              props.cooldown-ms = 150;
              content.move-column-to-workspace-up = _: { };
            };
            "Mod+WheelScrollRight".focus-column-right = _: { };
            "Mod+WheelScrollLeft".focus-column-left = _: { };
            "Mod+Ctrl+WheelScrollRight".move-column-right = _: { };
            "Mod+Ctrl+WheelScrollLeft".move-column-left = _: { };
            "Mod+Shift+WheelScrollDown".focus-column-right = _: { };
            "Mod+Shift+WheelScrollUp".focus-column-left = _: { };
            "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = _: { };
            "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = _: { };

            "Mod+BracketLeft".consume-or-expel-window-left = _: { };
            "Mod+BracketRight".consume-or-expel-window-right = _: { };
            "Mod+Comma".consume-window-into-column = _: { };
            "Mod+Period".expel-window-from-column = _: { };

          };

        };
      };
    };
}
