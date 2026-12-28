{
  perSystem = { pkgs, self', ... }: {
    devShells.rust = pkgs.mkShell {
      inputsFrom = [ self'.devShells.gcc ];
      packages = with pkgs; [
        rustc
        cargo
        rustfmt
        clippy
        rust-analyzer
      ];
    };
  };
}
