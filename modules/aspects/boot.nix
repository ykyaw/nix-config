{
  flake.modules.nixos.workstation = { pkgs, ... }: {
    boot = {
      kernelPackages = pkgs.linuxPackages_latest;
      loader = {
        limine = {
          enable = true;
          maxGenerations = 20;
          secureBoot = {
            enable = true;
            autoGenerateKeys = true;
            autoEnrollKeys.enable = true;
          };
        };
        efi.canTouchEfiVariables = true;
      };
    };

    environment.persistence."/persist".directories = [ "/var/lib/sbctl" ];
  };
}
