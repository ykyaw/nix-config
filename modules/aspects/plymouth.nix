{
  flake.modules.nixos.workstation = {
    boot = {
      plymouth.enable = true;
      consoleLogLevel = 3;
      kernelParams = [
        "quiet"
        "splash"
        "udev.log_level=3"
      ];
    };
  };
}
