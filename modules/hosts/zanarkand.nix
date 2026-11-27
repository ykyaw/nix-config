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
      kernelModules = [ "kvm-amd" ];
    };

    zramSwap.enable = true;

    services.fwupd.enable = true;
  };
}
