{
  allowedUnfreePackages = [
    "steam"
    "steam-unwrapped"
    "xone-dongle-firmware"
  ];

  flake.modules.nixos.workstation = { pkgs, ... }: {
    programs = {
      steam = {
        enable = true;
        extraCompatPackages = [ pkgs.proton-ge-bin ];
        # Steam runs on the host network namespace: the VPN never touches it.
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };
      # `gamemoderun %command%` in a game's launch options.
      gamemode.enable = true;
      # `gamescope -f -- %command%` for games that misbehave on a tiling WM.
      gamescope = {
        enable = true;
        capSysNice = true;
      };
    };

    hardware.xone.enable = true;

    users.users.thatoe.extraGroups = [ "gamemode" ];

    environment.systemPackages = [ pkgs.mangohud ];
  };
}
