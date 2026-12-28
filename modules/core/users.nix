{
  flake.nixosModules.users = { pkgs, workstationUser, ... }: {
    users.users.${workstationUser} = {
      shell = pkgs.zsh;
      isNormalUser = true;
      description = "Jared";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
    };
  };
}
