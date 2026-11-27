# 8TB SATA SSD: LUKS2 -> ext4, media only, mounted at /data.
#
# It shares the root passphrase: systemd in the initrd caches the passphrase
# you type for CRYPTROOT and tries it on this disk too, so there's still one
# prompt at boot. `nofail` means a missing disk doesn't block booting.
{
  flake.modules.nixos.zanarkand = {
    boot.initrd.luks.devices.media = {
      device = "/dev/disk/by-label/CRYPTMEDIA";
      allowDiscards = true;
      crypttabExtraOpts = [ "nofail" ];
    };

    # Media services use RequiresMountsFor, so they never write into the
    # tmpfs root when the disk is absent.
    fileSystems."/data" = {
      device = "/dev/mapper/media";
      fsType = "ext4";
      options = [
        "noatime"
        "nofail"
        "x-systemd.device-timeout=10s"
      ];
    };
  };
}
