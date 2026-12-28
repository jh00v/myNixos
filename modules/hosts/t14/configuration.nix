{ self, ... }:
{
  flake.nixosModules.t14Configuration = { pkgs, ... }: {
    imports = [
      ./_hardware.nix
      self.nixosModules.workstation
    ];

    networking.hostName = "t14";
    _module.args.workstationUser = "jaredh";
    system.stateVersion = "26.05";
    users.users.jaredh.packages = [ pkgs.kdePackages.kate ];

    hardware = {
      enableRedistributableFirmware = true;
      cpu.amd.updateMicrocode = true;
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      bluetooth = {
        enable = true;
        powerOnBoot = false;
      };
    };

    services = {
      printing.enable = true;
      power-profiles-daemon.enable = true;
      upower.enable = true;
      fwupd.enable = true;
      fstrim.enable = true;
    };

    environment.systemPackages = with pkgs; [
      brightnessctl
      mangohud
      vulkan-tools
    ];
  };
}
