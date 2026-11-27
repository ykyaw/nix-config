# Shared base for the media server. Folder layout follows the TRaSH guides:
# downloads and library live on the SAME filesystem, so Sonarr/Radarr import
# with instant hardlinks instead of copying (and you keep seeding).
#
#   /mnt/media/torrents/{tv,movies}   qBittorrent saves here
#   /mnt/media/library/{tv,movies}    Sonarr/Radarr hardlink here, Jellyfin reads here
{
  flake.modules.nixos.media = { lib, ... }: {
    options.media = {
      root = lib.mkOption {
        type = lib.types.str;
        default = "/mnt/media";
      };
      lanSubnet = lib.mkOption {
        type = lib.types.str;
        # TODO: your home LAN, e.g. what `ip -4 addr` shows for the desktop.
        default = "192.168.1.0/24";
      };
    };

    config = {
      users.groups.media = { };
      users.users.thatoe.extraGroups = [ "media" ];

      # setgid dirs so everything created inside stays group `media`.
      systemd.tmpfiles.settings."10-media" =
        lib.genAttrs
          [
            "/mnt/media/torrents"
            "/mnt/media/torrents/tv"
            "/mnt/media/torrents/movies"
            "/mnt/media/library"
            "/mnt/media/library/tv"
            "/mnt/media/library/movies"
          ]
          (_: {
            d = {
              mode = "2775";
              user = "thatoe";
              group = "media";
            };
          });
    };
  };
}
