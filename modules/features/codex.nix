{
  flake.nixosModules.codex =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        codex
        git
        gh
      ];
    };
}
