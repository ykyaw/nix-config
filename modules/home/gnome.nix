{
  flake.modules.homeManager.gnome =
    { pkgs, ... }:
    let
      extensions = with pkgs.gnomeExtensions; [
        appindicator
        blur-my-shell
        caffeine
        hot-edge
      ];
    in
    {
      home.packages = extensions;

      dconf = {
        enable = true;
        settings = {
          "org/gnome/desktop/interface" = {
            accent-color = "teal";
            color-scheme = "prefer-dark";
          };
          "org/gnome/desktop/peripherals/keyboard".numlock-state = true;
          "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
          "org/gnome/desktop/screensaver".lock-enabled = false;
          "org/gnome/desktop/wm/preferences".resize-with-right-button = true;
          "org/gnome/settings-daemon/plugins/power".sleep-inactive-ac-timeout = 1800;
          "org/gnome/shell" = {
            enabled-extensions = map (ext: ext.extensionUuid) extensions;
            favorite-apps = [
              "com.mitchellh.ghostty.desktop"
              "firefox.desktop"
              "codium.desktop"
              "dbeaver.desktop"
              "bruno.desktop"
              "teams-for-linux.desktop"
              "discord.desktop"
              "spotify.desktop"
              "steam.desktop"
            ];
          };
          "org/gnome/shell/extensions/blur-my-shell/panel".blur = false;
          "org/gnome/shell/weather".automatic-location = true;
          "org/gnome/system/location".enabled = true;
          "org/gtk/gtk4/settings/file-chooser".show-hidden = true;
        };
      };
    };
}
