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
      packages = self.packages.${pkgs.stdenv.hostPlatform.system};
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
        noctalia = sessionService "Noctalia desktop shell" (lib.getExe packages.myNoctalia);
        niri-refresh =
          (sessionService "Select the fastest preferred-resolution display mode" "${lib.getExe pkgs.python3} ${./niri-refresh.py}")
          // {
            path = [ config.programs.niri.package ];
          };
        niri-idle = sessionService "Lock after five minutes and blank displays after ten" (
          lib.getExe packages.niri-idle
        );
      };
    };
}
