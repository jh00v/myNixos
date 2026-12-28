{

  flake.nixosModules.shell = { pkgs, config, ... }: {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        ll = "ls -l";
        edit = "sudo -e";
        rebuild = "sudo nixos-rebuild switch --flake ${config.programs.nh.flake}#${
          if config.networking.hostName == "tranqui" then "myMachine" else config.networking.hostName
        }";
        update = "nix flake update --flake ${config.programs.nh.flake}";
        check = "nix flake check ${config.programs.nh.flake}";
        generations = "nixos-rebuild list-generations";
      };

      ohMyZsh = {
        enable = true;

        plugins = [
          "git"
          "sudo"
          "systemd"
        ];

        theme = "";
      };

      # Load Powerlevel10k from the Nix store
      promptInit = ''
        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme

        source ${./p10k.zsh}
        eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"
      '';
    };

    environment.systemPackages = with pkgs; [
      zsh-powerlevel10k
    ];

  };
}
