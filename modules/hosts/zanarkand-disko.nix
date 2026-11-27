# Declarative layout for the 4TB NVMe. Replaces the hand-written fileSystems
# and keeps the old labels (BOOT, CRYPTROOT, ROOT) so btrbk and muscle memory
# still work. The 8TB media SSD is deliberately NOT managed by disko, so a
# `disko --mode destroy,format,mount` can never touch it.
{ inputs, ... }: {
  flake.modules.nixos.zanarkand = {
    imports = [ inputs.disko.nixosModules.disko ];

    disko.devices = {
      disk.nvme = {
        type = "disk";
        # TODO: set from `ls -l /dev/disk/by-id/` in the installer.
        device = "/dev/disk/by-id/nvme-CHANGE-ME";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "2G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                extraArgs = [ "-n" "BOOT" ];
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0077"
                  "dmask=0077"
                ];
              };
            };
            luks = {
              size = "100%";
              content = {
                type = "luks";
                name = "root";
                extraFormatArgs = [ "--label" "CRYPTROOT" ];
                settings.allowDiscards = true;
                content = {
                  type = "btrfs";
                  extraArgs = [ "-f" "-L" "ROOT" ];
                  subvolumes =
                    let
                      opts = [
                        "noatime"
                        "compress=zstd"
                      ];
                    in
                    {
                      home = {
                        mountpoint = "/home";
                        mountOptions = opts;
                      };
                      nix = {
                        mountpoint = "/nix";
                        mountOptions = opts;
                      };
                      persist = {
                        mountpoint = "/persist";
                        mountOptions = opts;
                      };
                    };
                };
              };
            };
          };
        };
      };

      nodev."/" = {
        fsType = "tmpfs";
        mountOptions = [
          "mode=0755"
          "size=25%"
        ];
      };
    };

    fileSystems."/persist".neededForBoot = true;
  };
}
