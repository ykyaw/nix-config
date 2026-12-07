{
  flake.modules.nixos.thatoe = { config, ... }: {
    sops.secrets.user_password.neededForUsers = true;

    users = {
      mutableUsers = false;
      users.thatoe = {
        isNormalUser = true;
        extraGroups = [ "wheel" ];
        hashedPasswordFile = config.sops.secrets.user_password.path;
      };
    };

    home-manager.users.thatoe = { config, ... }: {
      sops = {
        secrets = {
          ssh_key.path = "${config.home.homeDirectory}/.ssh/id_ed25519";
          npm_token = { };
        };
        templates.npmrc.content = ''
          @novade:registry=https://npm.pkg.github.com
          //npm.pkg.github.com/:_authToken=${config.sops.placeholder.npm_token}
        '';
      };

      home = {
        file.".ssh/id_ed25519.pub".source = ./thatoe.pub;
        sessionVariables.NPM_CONFIG_USERCONFIG = config.sops.templates.npmrc.path;
      };
    };
  };
}
