{ self, ... }: {

  flake.nixosModules.workstation = { pkgs, ... }: {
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

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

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
