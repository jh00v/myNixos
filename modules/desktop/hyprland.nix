{ self, ... }:
{
  flake.nixosModules.hyprland =
    { pkgs, lib, ... }:
    let
      packages = self.packages.${pkgs.stdenv.hostPlatform.system};
      colors = (import ./_palette.nix).dark;
      noctalia = lib.getExe packages.myNoctalia;
      idle = pkgs.writeShellScript "hyprland-idle" ''
        exec ${lib.getExe pkgs.swayidle} -w \
          timeout 300 '${noctalia} msg session lock' \
          timeout 600 'hyprctl dispatch "hl.dsp.dpms({action=\"off\"})"' \
          resume 'hyprctl dispatch "hl.dsp.dpms({action=\"on\"})"'
      '';
    in
    {
      programs.hyprland.enable = true;
      environment.etc."xdg/hypr/hyprland.lua".source = pkgs.replaceVars ./hyprland.lua {
        inherit noctalia idle;
        terminal = lib.getExe packages.myGhostty;
        browser = lib.getExe pkgs.firefox;
        screenshot = lib.getExe pkgs.grimblast;
        active = lib.removePrefix "#" colors.mPrimary;
        inactive = lib.removePrefix "#" colors.mOutline;
      };
    };
}
