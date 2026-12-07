{
  allowedUnfreePackages = [
    "discord"
    "discord-unwrapped"
    "spotify"
  ];

  flake.modules.homeManager.apps = { pkgs, ... }: {
    home.packages = with pkgs; [
      bruno
      dbeaver-bin
      discord
      spotify
      teams-for-linux
    ];
  };
}
