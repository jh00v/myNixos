{
  flake.nixosModules.gaming = {
    programs = {
      steam.enable = true;
      gamemode.enable = true;
      gamescope.enable = true;
    };
  };
}
