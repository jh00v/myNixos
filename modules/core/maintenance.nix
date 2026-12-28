{
  flake.nixosModules.maintenance = {
    nix.settings.auto-optimise-store = true;
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    boot.loader.systemd-boot.configurationLimit = 15;
  };
}
