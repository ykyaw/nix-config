# Noctalia v5 desktop shell (bar, launcher, notifications, OSD, lock screen,
# wallpaper, clipboard). Runs as a systemd user service tied to the Umbriel
# session's graphical-session.target.
{ inputs, ... }: {
  flake.modules.nixos.workstation = { pkgs, ... }: {
    imports = [ inputs.noctalia.nixosModules.default ];

    programs.noctalia = {
      enable = true;
      # NetworkManager, Bluetooth, UPower and power-profiles-daemon, which the
      # network, bluetooth, battery and power-profile widgets talk to.
      recommendedServices.enable = true;
    };

    # External monitor brightness over DDC/CI from the shell's brightness OSD.
    hardware.i2c.enable = true;
    users.users.thatoe.extraGroups = [ "i2c" ];

    # Secret Service provider, so Noctalia (and apps) can persist credentials.
    services.gnome.gnome-keyring.enable = true;

    # HEIC/AVIF wallpapers and previews (dlopen'd by Noctalia).
    environment.systemPackages = [ pkgs.libheif ];

    environment.persistence."/persist".directories = [ "/var/lib/bluetooth" ];
  };

  flake.modules.homeManager.workstation = { pkgs, ... }: {
    imports = [ inputs.noctalia.homeModules.default ];

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      # Commands that Noctalia features or plugins shell out to.
      extraPackages = with pkgs; [
        ddcutil
        wl-clipboard
      ];
      settings.theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };
    };
  };
}
