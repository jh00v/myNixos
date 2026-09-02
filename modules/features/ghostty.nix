{ self, inputs, ... }: {
  flake.nixosModules.ghostty = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.myGhostty
    ];

    fonts.packages = [
      pkgs.meslo-lgs-nf
    ];
  };

  perSystem = { pkgs, ... }: {
    packages.myGhostty = inputs.wrapper-modules.wrappers.ghostty.wrap {
      inherit pkgs;

      settings = {
        "font-family" = "MesloLGS NF";
        "font-size" = 15;

        theme = "noctalia";

        "background-opacity" = 0.70;

        "window-padding-x" = 15;
        "window-padding-y" = 15;
        "window-padding-balance" = true;

        "window-decoration" = false;

        "shell-integration" = "zsh";
        "shell-integration-features" =
          "cursor,sudo,title,ssh-env,ssh-terminfo";
      };
    };
  };
}
