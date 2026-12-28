{
  perSystem = { pkgs, ... }: {
    # The Linux stdenv used by mkShell provides GCC.
    devShells.gcc = pkgs.mkShell {
      packages = [ pkgs.pkg-config ];
    };
  };
}
