{
  flake.modules.homeManager.ghostty = { lib, pkgs, ... }: {
    programs.ghostty = {
      enable = true;
      settings = {
        font-family = "Berkeley Mono";
        background-opacity = 0.9;
        background-blur = true;
        theme = "Gruvbox Dark Hard";
        command = "${lib.getExe pkgs.fish} -li";
      };
    };
  };
}
