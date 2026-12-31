{ self, ... }: {

  flake.nixosModules.myMachineConfiguration = {
    imports = [
      self.nixosModules.myMachineHardware
      self.nixosModules.workstation
      self.nixosModules.hyprland
      self.nixosModules.backups
      self.nixosModules.qwen
    ];

    _module.args.workstationUser = "jared";
    networking.hostName = "tranqui";

    system.stateVersion = "26.05";
  };
}
