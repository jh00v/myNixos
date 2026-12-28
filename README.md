## Development shells

Run `nix develop .#gcc` for GCC and pkg-config or `nix develop .#rust`
for both plus Rust, Cargo, Clippy, rustfmt and rust-analyzer. From another
project directory, use `nix develop ~/myNixOs#rust` and start Neovim
inside the shell for Rust language support.
