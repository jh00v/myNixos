{
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  openssl,
}:
rustPlatform.buildRustPackage {
  pname = "strata";
  version = "0.1.0-cd6ec5d";
  src = fetchFromGitHub {
    owner = "mehbul";
    repo = "strata";
    rev = "cd6ec5d09389bd6abfb19b3ded9badece3f56841";
    hash = "sha256-LFGHwjWSpjVksLCdPGPcsdTXgyIwr6tcGGe9mcaPDUI=";
  };
  cargoHash = "sha256-9oRoisfuI84cpBz2DxNvpH3W3kcePMUWWwaDKW+6nKE=";
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    aws-lc
    openssl
  ];
  # The upstream CLI imports its Windows service and tray even on Linux.
  postPatch = ''
    sed -i '/^tray-icon =/i [target.cfg(windows).dependencies]' Cargo.toml
    sed -i "s/target.cfg(windows)/target.'cfg(windows)'/" Cargo.toml
    sed -i '/^mod tray;/d; /^mod winservice;/d;
      /    if cli.service_run {/,/^    }$/c\    if cli.service_run { bail!("Use systemd on Linux"); }
      /        Commands::ServiceWindows {/,/            tray::run(listen, model, ctx).await?/c\        Commands::ServiceWindows { .. } | Commands::Tray { .. } => { bail!("Use systemd on Linux");
    ' src/main.rs
  '';
}
