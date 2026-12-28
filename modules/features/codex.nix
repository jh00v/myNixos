{
  flake.nixosModules.codex =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        codex
        git
        gh

        # Rust toolchain
        rustc
        cargo
        rustfmt
        clippy
        rust-analyzer

        # Native build tools
        pkg-config
        gcc
      ];
    };
}
