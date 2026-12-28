{ self, inputs, ... }: {

  flake.nixosModules.kitty = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.myKitty
    ];
  };

  perSystem = { pkgs, ... }: {
    packages.myKitty = inputs.wrapper-modules.wrappers.kitty.wrap {
      inherit pkgs;
      settings = {
        shell_integration = "enabled";

        enable_audio_bell = false;

        window_padding_width = 15;

        background_opacity = 0.70;

      };

      font = {
        name = "MesloLGS NF";
        size = 15;
      };

    };
  };
}
