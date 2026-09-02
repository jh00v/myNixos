{ self, inputs, ... }: {
  
  flake.nixosModules.shell = { pkgs, lib, ... }: {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        ll = "ls -l";
        edit = "sudo -e";
        update = "sudo nixos-rebuild switch";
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

        # Load your generated Powerlevel10k configuration
        [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
      '';
    };

    environment.systemPackages = with pkgs; [
      zsh-powerlevel10k
    ];

    users.users.jared.shell = pkgs.zsh;
  };
}


 
