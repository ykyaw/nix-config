{
  flake.modules.nixos.umbriel = { config, lib, pkgs, ... }: {
    programs = {
      umbriel.enable = true;
      noctalia = {
        enable = true;
        recommendedServices.enable = true;
        systemd = {
          enable = true;
          target = "umbriel-session.target";
        };
      };
    };

    services = {
      greetd.settings.initial_session = {
        user = "thatoe";
        command = lib.getExe' config.programs.umbriel.package "start-umbriel";
      };
      displayManager.noctalia-greeter.enable = true;
      gnome.gnome-keyring.enable = true;
    };

    # greetd's autologin skips PAM auth, so hand the disk encryption password
    # from boot to gnome-keyring in the session stage to unlock it.
    security.pam.services.greetd.rules.session.fdeBootPassword = {
      order = config.security.pam.services.greetd.rules.session.login.order - 10;
      control = "optional";
      modulePath = "${pkgs.pam_fde_boot_pw}/lib/security/pam_fde_boot_pw.so";
      settings.inject_for = "gkr";
    };

    # Noctalia's lock screen authenticates through the "noctalia" PAM service.
    security.pam.services.noctalia = { };

    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    environment.systemPackages = [ pkgs.luciole ];
  };

  # Linked to the repo checkout rather than the store, so edits apply live
  # (Umbriel reloads on save) without a rebuild.
  flake.modules.homeManager.umbriel = { config, ... }: {
    xdg.configFile."umbriel/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink
        "${config.home.homeDirectory}/Projects/nix-config/modules/features/umbriel/config.toml";
  };
}
