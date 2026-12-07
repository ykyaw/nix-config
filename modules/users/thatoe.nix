{
  flake.modules.nixos.thatoe = {
    users = {
      mutableUsers = false;
      users.thatoe = {
        isNormalUser = true;
        extraGroups = [ "wheel" ];
        hashedPasswordFile = "/persist/password";
      };
    };
  };
}
