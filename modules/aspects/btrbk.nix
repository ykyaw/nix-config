# Local, hourly-ish snapshots of /home and /persist on the NVMe. These protect
# against `rm` mistakes, not disk failure: the old target on the btrfs DATA
# disk is gone (the new 8TB disk is ext4 and can't receive btrfs snapshots).
{
  flake.modules.nixos.workstation = {
    services.btrbk.instances.btrbk.settings = {
      snapshot_preserve_min = "2d";
      snapshot_preserve = "14d";

      volume."/mnt/btr_root" = {
        snapshot_dir = ".snapshots";
        subvolume = {
          home = { };
          persist = { };
        };
      };
    };

    systemd.tmpfiles.rules = [ "d /mnt/btr_root/.snapshots 0755 root root -" ];

    fileSystems."/mnt/btr_root" = {
      device = "/dev/disk/by-label/ROOT";
      fsType = "btrfs";
      options = [
        "subvolid=5"
        "noatime"
      ];
    };
  };
}
