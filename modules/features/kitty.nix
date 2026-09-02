{ self, inputs, ... }: {
  
  flake.nixosModules.kitty = { pkgs, lib, ... }: {
     environment.systemPackages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.myKitty
      ];  
   };


  perSystem = { pkgs, lib, self', ... }: {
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

     # themeFile = "noctalia";

      extraConfig = '' include ''${XDG_CONFIG_HOME}/kitty/themes/noctalia.conf '';
    };
  };
}

