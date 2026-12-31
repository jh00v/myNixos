{ self, ... }: {

  flake.nixosModules.workstation = { pkgs, config, ... }: {
    imports = [
      self.nixosModules.boot
      self.nixosModules.networking
      self.nixosModules.users
      self.nixosModules.audio
      self.nixosModules.maintenance
      self.nixosModules.development
      self.nixosModules.niri
      self.nixosModules.shell
      self.nixosModules.fastfetch
      self.nixosModules.ghostty
      self.nixosModules.greeter
      self.nixosModules.gaming
      self.nixosModules.codex
      self.nixosModules.nvim
    ];

    time.timeZone = "America/Los_Angeles";

    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = pkgs.lib.genAttrs [
      "LC_ADDRESS"
      "LC_IDENTIFICATION"
      "LC_MEASUREMENT"
      "LC_MONETARY"
      "LC_NAME"
      "LC_NUMERIC"
      "LC_PAPER"
      "LC_TELEPHONE"
      "LC_TIME"
    ] (_: config.i18n.defaultLocale);

    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    nixpkgs.config.allowUnfree = true;

    environment.systemPackages = with pkgs; [
      wget
      superfile
      firefox
    ];

    systemd.user.services.niri.enableDefaultPath = false;

    security.polkit.enable = true;

  };
}
