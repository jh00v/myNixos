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
      colors = (import ./_palette.nix).dark;
      workspaces = [
        "1"
        "2"
        "3"
        "4"
        "5"
      ];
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

          workspaces = lib.genAttrs workspaces (_: _: { });
          binds = import ./_niri-binds.nix {
            inherit lib workspaces;
            terminal = lib.getExe self'.packages.myGhostty;
            browser = lib.getExe pkgs.firefox;
            noctalia = lib.getExe self'.packages.myNoctalia;
          };
        };
      };
    };
}
