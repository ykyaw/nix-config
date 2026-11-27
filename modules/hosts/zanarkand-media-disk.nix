{
  flake.modules.nixos.zanarkand = {
    # 8TB SATA SSD, ext4, media only. Label it once with `e2label /dev/sdX1 MEDIA`.
    # nofail: the desktop still boots if the disk is missing; media services
    # use RequiresMountsFor so they never write into the tmpfs root instead.
    fileSystems."/mnt/media" = {
      device = "/dev/disk/by-label/MEDIA";
      fsType = "ext4";
      options = [
        "noatime"
        "nofail"
        "x-systemd.device-timeout=10s"
      ];
    };
  };
}
