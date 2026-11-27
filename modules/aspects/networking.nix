{
  flake.modules.nixos.workstation = {
    networking = {
      networkmanager.enable = true;
      firewall.enable = true;
    };

    environment.persistence."/persist".directories = [
      {
        directory = "/etc/NetworkManager/system-connections";
        mode = "0700";
      }
      "/var/lib/NetworkManager"
    ];
  };
}
