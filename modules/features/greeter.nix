{ inputs, ... }:

{
  flake.nixosModules.greeter =
    { pkgs, ... }:
    {
      imports = [
        inputs.noctalia-greeter.nixosModules.default
      ];

      programs.noctalia-greeter = {
        enable = true;

        settings = {
          session.default = "niri";
          user.default = "jared";

          appearance = {
            scheme = "Synced";
            password_style = "default";
            theme_mode = "dark";
          };

          keyboard = {
            layout = "us";
          };

          cursor = {
            theme = "Adwaita";
            size = 24;
          };
        };
      };
    };
}
