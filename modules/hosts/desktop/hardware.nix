{
  flake.nixosModules.myMachineHardware =
    {
      config,
      lib,
      modulesPath,
      ...
    }:

    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot = {
        initrd.availableKernelModules = [
          "xhci_pci"
          "ahci"
          "nvme"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
        initrd.kernelModules = [ ];
        kernelModules = [ "kvm-amd" ];
        extraModulePackages = [ ];
      };

      fileSystems = {
        "/" = {
          device = "/dev/disk/by-uuid/940c6cf5-8fba-49ee-8caf-76d397766b1d";
          fsType = "ext4";
        };

        "/boot" = {
          device = "/dev/disk/by-uuid/BBCF-33FF";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };

        # Samsung PM881 SATA SSD. Keep the desktop bootable if it is disconnected.
        "/mnt/games" = {
          device = "/dev/disk/by-uuid/2239523f-0e2c-40b9-9ddd-3b3a801e8b6a";
          fsType = "ext4";
          options = [
            "nofail"
            "x-systemd.device-timeout=5s"
            "noatime"
            "nodev"
            "nosuid"
          ];
        };

      };
      swapDevices = [
        { device = "/dev/disk/by-uuid/816b7480-bfff-472c-bd2d-48198a1b46c4"; }
      ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
