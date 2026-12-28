{
  flake.nixosModules.networking = {
    networking.networkmanager.enable = true;
    services.tailscale.enable = true;
  };
}
