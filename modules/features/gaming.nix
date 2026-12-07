{ config, ... }: {
  allowedUnfreePackages = [
    "steam"
    "steam-unwrapped"
  ];

  flake.modules.nixos.gaming = { pkgs, ... }: {
    programs.steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    environment.systemPackages = [ pkgs.xclicker ];

    home-manager.sharedModules = [ config.flake.modules.homeManager.gaming ];
  };

  flake.modules.homeManager.gaming =
    { pkgs, ... }:
    let
      fixSteamIcons = pkgs.writeShellApplication {
        name = "fix-steam-icons";
        runtimeInputs = with pkgs; [
          coreutils
          findutils
          gnugrep
          gnused
        ];
        text = ''
          # Collect every steamapps dir. If any library is unreachable (e.g. an
          # unmounted disk), skip cleanup so installed games aren't removed.
          vdf="$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"
          cleanup=false
          libs=()
          if [ -f "$vdf" ]; then
            cleanup=true
            while IFS= read -r lib; do
              if [ -d "$lib/steamapps" ]; then
                libs+=("$lib/steamapps")
              else
                cleanup=false
              fi
            done < <(grep -Po '^\s*"path"\s+"\K[^"]+' "$vdf")
            [ "''${#libs[@]}" -gt 0 ] || cleanup=false
          fi

          installed() {
            for lib in "''${libs[@]}"; do
              [ -e "$lib/appmanifest_$1.acf" ] && return 0
            done
            return 1
          }

          for f in "$HOME"/.local/share/applications/*.desktop; do
            [ -e "$f" ] || continue
            id=$(grep -Eo 'steam://rungameid/[0-9]+' "$f" | sed 's#.*/##' || true)
            [ -n "$id" ] || continue

            # Real app IDs are 32-bit; longer ones are non-Steam game shortcuts.
            if $cleanup && [ "''${#id}" -le 10 ] && ! installed "$id"; then
              rm -f "$f"
              find "$HOME/.local/share/icons/hicolor" -name "steam_icon_$id.png" -delete 2>/dev/null || true
              continue
            fi

            grep -q '^StartupWMClass=' "$f" \
              || sed -i "/^\[Desktop Entry\]/a StartupWMClass=steam_app_$id" "$f"
            grep -q '^NoDisplay=' "$f" \
              || sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "$f"
          done
        '';
      };
    in
    {
      systemd.user.services.fix-steam-icons = {
        Unit.Description = "Fix Steam game shortcuts for GNOME and remove uninstalled ones";
        Service = {
          Type = "oneshot";
          ExecStart = "${fixSteamIcons}/bin/fix-steam-icons";
        };
        Install.WantedBy = [ "default.target" ];
      };

      systemd.user.paths.fix-steam-icons = {
        Unit.Description = "Watch for new Steam game shortcuts";
        Path.PathChanged = "%h/.local/share/applications";
        Install.WantedBy = [ "default.target" ];
      };
    };
}
