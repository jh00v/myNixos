{ self, ... }:
{
  flake.nixosModules.session =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      niri = lib.getExe config.programs.niri.package;
      noctalia = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.myNoctalia;
      sessionService = description: command: {
        inherit description;
        after = [ "niri.service" ];
        enableDefaultPath = false;
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        unitConfig.ConditionEnvironment = "NIRI_SOCKET";
        serviceConfig = {
          ExecStart = command;
          Restart = "on-failure";
          RestartSec = 3;
        };
      };
    in
    {
      systemd.user.services = {
        noctalia = sessionService "Noctalia desktop shell" noctalia;
        niri-refresh =
          (sessionService "Select the fastest preferred-resolution display mode" "${lib.getExe pkgs.python3} ${./niri-refresh.py}")
          // {
            path = [ config.programs.niri.package ];
          };
        niri-idle = sessionService "Lock after five minutes and blank displays after ten" (
          "${lib.getExe pkgs.swayidle} -w"
          + " timeout 300 '${noctalia} msg session lock'"
          + " timeout 600 '${niri} msg action power-off-monitors'"
          + " resume '${niri} msg action power-on-monitors'"
        );
      };
    };
}
