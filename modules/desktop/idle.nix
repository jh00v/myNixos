{ inputs, ... }:
{
  perSystem =
    {
      pkgs,
      lib,
      self',
      ...
    }:
    let
      noctalia = lib.getExe self'.packages.myNoctalia;
      niri = lib.getExe self'.packages.myNiri;
      dpms = action: "hyprctl dispatch 'hl.dsp.dpms({action=\"${action}\"})'";
      idle =
        { off, on }:
        inputs.wrapper-modules.wrappers.swayidle.wrap {
          inherit pkgs;
          timeouts = [
            {
              timeout = 300;
              command = "${noctalia} msg session lock";
            }
            {
              timeout = 600;
              command = off;
              resumeCommand = on;
            }
          ];
        };
    in
    {
      packages.niri-idle = idle {
        off = "${niri} msg action power-off-monitors";
        on = "${niri} msg action power-on-monitors";
      };
      packages.hyprland-idle = idle {
        off = dpms "off";
        on = dpms "on";
      };
    };
}
