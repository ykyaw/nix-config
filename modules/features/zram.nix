{
  flake.modules.nixos.zram = {
    services.zram-generator = {
      enable = true;
      settings.zram0 = {
        zram-size = "min(ram, 8192)";
        compression-algorithm = "zstd";
      };
    };

    boot.kernel.sysctl = {
      # Swapping to zram is cheap, so prefer it over dropping file cache.
      "vm.swappiness" = 180;
      # Disable swap readahead; it helps disks, not RAM.
      "vm.page-cluster" = 0;
    };
  };
}
