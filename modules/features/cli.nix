{
  flake.modules.homeManager.cli = { pkgs, ... }: {
    home.packages = with pkgs; [
      lazydocker
      lazygit
      ncdu
      yazi
    ];
  };
}
