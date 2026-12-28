{
  flake.nixosModules.backups = { config, lib, ... }: {
    options.desktop.backups.enable = lib.mkEnableOption "daily home backups to /mnt/backup";
    config = lib.mkIf config.desktop.backups.enable {
      services.restic.backups.home = {
        paths = [ "/home/jared" ];
        exclude = [
          "/home/jared/.cache"
          "/home/jared/.local/share/Steam/steamapps"
        ];
        repository = "/mnt/backup/restic";
        passwordFile = "/etc/restic/home.password";
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
        };
      };
      systemd.services.restic-backups-home.unitConfig.ConditionPathIsMountPoint = "/mnt/backup";
    };
  };
}
