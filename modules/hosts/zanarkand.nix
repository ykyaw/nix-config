{ inputs, ... }: {
  flake.nixosConfigurations.zanarkand = inputs.nixpkgs.lib.nixosSystem {
    modules = [ inputs.self.modules.nixos.zanarkand ];
  };

  flake.modules.nixos.zanarkand = { modulesPath, ... }: {
    imports = [
      inputs.self.modules.nixos.workstation
      inputs.self.modules.nixos.media
    ]
    ++ (with inputs.nixos-hardware.nixosModules; [
      common-pc
      common-pc-ssd
      common-cpu-amd
      common-cpu-amd-pstate
      common-gpu-amd
    ])
    ++ [ (modulesPath + "/installer/scan/not-detected.nix") ];

    networking.hostName = "zanarkand";
    nixpkgs.hostPlatform = "x86_64-linux";

    boot = {
      initrd.availableKernelModules = [
        "nvme"
        "thunderbolt"
        "xhci_pci"
        "ahci"
        "usbhid"
        "usb_storage"
        "uas"
        "sd_mod"
      ];
      initrd.luks.devices.root = {
        device = "/dev/disk/by-label/CRYPTROOT";
        allowDiscards = true;
      };
      kernelModules = [ "kvm-amd" ];
    };

    # 4TB NVMe: 4G ESP (BOOT) + LUKS2 (CRYPTROOT) -> btrfs (ROOT) with
    # subvolumes home, nix and persist. Root itself is a tmpfs (impermanence).
    fileSystems =
      let
        btrfs = subvol: {
          device = "/dev/disk/by-label/ROOT";
          fsType = "btrfs";
          options = [
            "subvol=${subvol}"
            "noatime"
            "compress=zstd"
          ];
        };
      in
      {
        "/" = {
          device = "none";
          fsType = "tmpfs";
          options = [
            "mode=0755"
            "size=25%"
          ];
        };
        "/boot" = {
          device = "/dev/disk/by-label/BOOT";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };
        "/home" = btrfs "home";
        "/nix" = btrfs "nix";
        "/persist" = btrfs "persist" // {
          neededForBoot = true;
        };
      };

    zramSwap.enable = true;

    services.fwupd.enable = true;
  };
}
