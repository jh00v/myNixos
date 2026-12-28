{
  flake.nixosModules.audio = {
    security.rtkit.enable = true;
    services.speechd.enable = false;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
