{ inputs, ... }: {
  flake.modules.nixos.workstation = {
    imports = [ inputs.impermanence.nixosModules.impermanence ];

    environment.persistence."/persist" = {
      hideMounts = true;
      directories = [
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/var/lib/systemd/timers"
        "/var/log"
        # State of every DynamicUser service (prowlarr, seerr, ...).
        {
          directory = "/var/lib/private";
          mode = "0700";
        }
      ];
      files = [ "/etc/machine-id" ];
    };
  };
}
