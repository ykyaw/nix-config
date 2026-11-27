{
  allowedUnfreePackages = [
    "discord"
    "discord-unwrapped"
    "spotify"
  ];

  flake.modules.homeManager.workstation = { pkgs, ... }: {
    # qbittorrent (desktop app) removed on purpose: it would torrent over the
    # host's normal connection. Use the VPN-confined service's web UI instead.
    home.packages = with pkgs; [
      bruno
      dbeaver-bin
      discord
      libreoffice
      nautilus
      pavucontrol
      spotify
      teams-for-linux
    ];
  };
}
