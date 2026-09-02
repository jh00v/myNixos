{ self, inputs, ... }: {

  flake.nixosModules.myMachineConfiguration = { lib, pkgs, ... }: {
    imports = [
      self.nixosModules.myMachineHardware
      self.nixosModules.niri
      self.nixosModules.shell
      self.nixosModules.ghostty
      self.nixosModules.greeter
      self.nixosModules.nvim
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    boot.kernelPackages = pkgs.linuxPackages_latest;

    networking.hostName = "tranqui"; # Define your hostname.
    networking.networkmanager.enable = true;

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

    users.users."jared" = {
      isNormalUser = true;
      description = "Jared";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      packages = with pkgs; [ ];
    };

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    nixpkgs.config.allowUnfree = true;

    programs = {
      niri.enable = true;
      steam.enable = true;
      gamemode.enable = true;

      gamescope.enable = true;
    };

    services.tailscale.enable = true;

    environment.systemPackages = with pkgs; [
      wget
      fastfetch
      superfile
      firefox
      git
      gh

      rustc
      cargo
      rustfmt
      clippy
      rust-analyzer
      pkg-config
      gcc
    ];

    fonts.packages = with pkgs; [
      meslo-lg
      nerd-fonts.jetbrains-mono
      nerd-fonts.noto
      nerd-fonts.meslo-lg
    ];

    #services.greetd = {
    # enable = true;
    #settings = {
    # default_session = {
    #  command = "${config.programs.niri.package}/bin/niri-session";
    # user = "jared";
    #};
    #};
    #};

    systemd.user.services.niri.enableDefaultPath = false;

    security.polkit.enable = true;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    system.stateVersion = "26.05"; # Did you read the comment?
  };
}
