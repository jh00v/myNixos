{ self, inputs, ... }:
{
  flake.nixosModules.fastfetch = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.myFastfetch
    ];
  };

  perSystem =
    { pkgs, ... }:
    let
      # Center the moon and ribbons in a square for Ghostty's Kitty graphics protocol.
      portrait = pkgs.runCommand "wuthering-waves.png" { } ''
        ${pkgs.imagemagick}/bin/magick ${../../assets/wallpapers/default.jpg} \
          -resize '768x768^' -gravity center -extent 768x768 -strip "PNG:$out"
      '';

      vermilion = "#ff7364";
      gold = "#f8c57d";
      ivory = "#fff0d6";
      row = type: key: format: { inherit type key format; };
    in
    {
      packages.myFastfetch = inputs.wrapper-modules.wrappers.fastfetch.wrap {
        inherit pkgs;
        settings = {
          logo = {
            type = "kitty-direct";
            source = "${portrait}";
            width = 26;
            height = 13;
            padding.right = 3;
          };
          display = {
            separator = "  ";
            color = {
              keys = gold;
              output = ivory;
            };
          };
          modules = [
            {
              type = "title";
              format = "{#${vermilion}}✦  {#${ivory}}{user-name}{#${gold}}@{#${ivory}}{host-name}";
            }
            {
              type = "custom";
              format = "{#${vermilion}}SOLARIS-3  ──  {#${gold}}WUTHERING WAVES";
            }
            "break"
            (row "os" "System " "{name} {version-id}")
            (row "kernel" "Kernel " "{release}")
            (row "wm" "Desktop" "{pretty-name} · {protocol-name}")
            (row "terminal" "Term   " "{pretty-name}")
            (row "shell" "Shell  " "{pretty-name}")
            "break"
            (row "cpu" "CPU    " "{name}")
            (row "gpu" "GPU    " "{name}")
            (row "memory" "Memory " "{used} / {total}")
            {
              type = "uptime";
              key = "Uptime ";
            }
          ];
        };
      };
    };
}
