# Auto-login straight into Umbriel (the disk is already unlocked by the LUKS
# passphrase), with tuigreet as the fallback after you log out.
{
  flake.modules.nixos.workstation = { pkgs, ... }: {
    services.greetd = {
      enable = true;
      settings = {
        initial_session = {
          command = "start-umbriel";
          user = "thatoe";
        };
        default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd start-umbriel";
      };
    };

    security.pam.services.greetd.enableGnomeKeyring = true;
  };
}
