{
  flake.nixosModules.development = { pkgs, workstationUser, ... }: {
    programs.direnv.enable = true;
    programs.nh = {
      enable = true;
      flake = "/home/${workstationUser}/myNixOs";
    };

    environment.systemPackages = with pkgs; [
      git
      gh
      lazygit
      statix
      deadnix
      nixfmt
      nix-output-monitor
      nvd
      fzf
      zoxide
      eza
      bat
    ];
  };

  perSystem = { pkgs, ... }: {
    # The Linux stdenv used by mkShell provides GCC.
    devShells.gcc = pkgs.mkShell {
      packages = [ pkgs.pkg-config ];
    };
  };
}
