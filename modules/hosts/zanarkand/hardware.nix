{ inputs, ... }: {
  flake.modules.nixos.zanarkand = { lib, modulesPath, ... }: {
    imports =
      with inputs.nixos-hardware.nixosModules;
      [
        common-pc
        common-pc-ssd
        common-cpu-amd
        common-cpu-amd-pstate
        common-gpu-amd
      ]
      ++ [ (modulesPath + "/installer/scan/not-detected.nix") ];

    boot = {
      initrd = {
        availableKernelModules = [
          "nvme"
          "thunderbolt"
          "xhci_pci"
          "ahci"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
        kernelModules = [ ];
        luks.devices = {
          root = {
            device = "/dev/disk/by-label/CRYPTROOT";
            allowDiscards = true;
          };
          data = {
            device = "/dev/disk/by-label/CRYPTDATA";
            allowDiscards = true;
          };
        };
      };
      kernelModules = [ "kvm-amd" ];
      extraModulePackages = [ ];
    };

    fileSystems = {
      "/" = {
        device = "none";
        fsType = "tmpfs";
        options = [ "mode=0755" ];
      };
      "/boot" = {
        device = "/dev/disk/by-label/BOOT";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };
      "/home" = {
        device = "/dev/mapper/root";
        fsType = "btrfs";
        options = [
          "subvol=home"
          "noatime"
          "compress=zstd:1"
        ];
      };
      "/nix" = {
        device = "/dev/mapper/root";
        fsType = "btrfs";
        options = [
          "subvol=nix"
          "noatime"
          "compress=zstd:1"
        ];
      };
      "/persist" = {
        device = "/dev/mapper/root";
        fsType = "btrfs";
        options = [
          "subvol=persist"
          "noatime"
          "compress=zstd:1"
        ];
        neededForBoot = true;
      };
      "/data" = {
        device = "/dev/mapper/data";
        fsType = "ext4";
        options = [
          "nofail"
          "noatime"
          "x-systemd.device-timeout=10s"
        ];
      };
    };

    swapDevices = [ ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  };
}
