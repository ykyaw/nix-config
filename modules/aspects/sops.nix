{ inputs, ... }: {
  flake.modules.nixos.workstation = {
    imports = [ inputs.sops-nix.nixosModules.sops ];

    sops = {
      defaultSopsFile = ../../secrets/secrets.yaml;
      # Decrypts with the persisted SSH host key (see ssh.nix).
      age.sshKeyPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];
      secrets.user-password.neededForUsers = true;
    };
  };

  flake.modules.homeManager.workstation = { config, ... }: {
    imports = [ inputs.sops-nix.homeManagerModules.sops ];

    sops = {
      defaultSopsFile = ../../secrets/secrets.yaml;
      # Must be absolute; the old relative path only worked by accident.
      age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
      secrets = {
        ssh-key.path = "${config.home.homeDirectory}/.ssh/id_ed25519";
        npmrc.path = "${config.home.homeDirectory}/.npmrc";
      };
    };
  };
}
