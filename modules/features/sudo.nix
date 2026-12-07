{
  flake.modules.nixos.sudo = {
    security.sudo.extraConfig = ''
      Defaults insults
      Defaults lecture=never
    '';
  };
}
