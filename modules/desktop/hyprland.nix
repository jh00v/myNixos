{ self, inputs, ... }:
{
  flake.nixosModules.hyprland = { pkgs, ... }: {
    programs.hyprland = {
      enable = true;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.myHyprland;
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
      lua = lib.generators.toLua { multiline = false; };
      colors = (import ./_palette.nix).dark;
      rgb = color: "rgb(${lib.removePrefix "#" color})";
      noctalia = lib.getExe self'.packages.myNoctalia;
      idle = lib.getExe self'.packages.hyprland-idle;
      monitors = [
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = "auto";
        }
        {
          output = "desc:AOC Q27G40XMN";
          mode = "2560x1440@144";
          position = "auto";
          scale = 1;
        }
      ];
      settings = {
        input = {
          kb_layout = "us";
          accel_profile = "flat";
          follow_mouse = 1;
        };
        general = {
          layout = "dwindle";
          gaps_in = 2;
          gaps_out = 4;
          border_size = 2;
          col = {
            active_border = rgb colors.mPrimary;
            inactive_border = rgb colors.mOutline;
          };
        };
      };
      curve = {
        type = "bezier";
        points = [
          [
            0.23
            1
          ]
          [
            0.32
            1
          ]
        ];
      };
      animation = {
        leaf = "global";
        enabled = true;
        speed = 1.5;
        bezier = "easeOutQuint";
      };
      rules = [
        {
          name = "picture-in-picture";
          match.title = "(?i)^picture[- ]in[- ]picture$";
          float = true;
          move = "monitor_w-window_w-24 monitor_h-window_h-24";
        }
        {
          name = "utilities";
          float = true;
          match.class = "^(org[.]gnome[.]FileRoller|pavucontrol|org[.]pulseaudio[.]pavucontrol)$";
        }
      ];
      binds = import ./_hyprland-binds.nix {
        inherit lib lua noctalia;
        terminal = lib.getExe self'.packages.myGhostty;
        browser = lib.getExe pkgs.firefox;
        screenshot = lib.getExe pkgs.grimblast;
      };
    in
    {
      packages.myHyprland = inputs.wrapper-modules.wrappers.hyprland.wrap {
        inherit pkgs;
        configFile = ''
          ${lib.concatMapStringsSep "\n" (monitor: "hl.monitor(${lua monitor})") monitors}
          hl.config(${lua settings})
          hl.curve(${lua animation.bezier}, ${lua curve})
          hl.animation(${lua animation})
          ${lib.concatMapStringsSep "\n" (rule: "hl.window_rule(${lua rule})") rules}

          hl.on("hyprland.start", function()
            hl.exec_cmd(${lua noctalia})
            hl.exec_cmd(${lua idle})
          end)

          ${binds}
        '';
      };
    };
}
