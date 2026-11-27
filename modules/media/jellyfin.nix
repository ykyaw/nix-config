# Jellyfin on the host network (NOT through the VPN), so the LG TV can reach it
# on the LAN at http://<desktop-ip>:8096.
{
  flake.modules.nixos.media = { config, lib, pkgs, ... }: {
    services.jellyfin = {
      enable = true;
      # 8096/tcp (HTTP), 8920/tcp, 1900/udp + 7359/udp (client auto-discovery).
      openFirewall = true;
    };

    # VAAPI hardware transcoding on the AMD GPU: in Jellyfin go to
    # Dashboard > Playback > Transcoding, pick "VAAPI", device /dev/dri/renderD128.
    users.users.jellyfin.extraGroups = [
      "media"
      "render"
      "video"
    ];
    hardware.graphics.enable = true;
    environment.systemPackages = [ pkgs.libva-utils ]; # `vainfo` to check codecs

    systemd.services.jellyfin.unitConfig.RequiresMountsFor = [ config.media.root ];

    environment.persistence."/persist".directories = [
      {
        directory = "/var/lib/jellyfin";
        user = "jellyfin";
        group = "jellyfin";
        mode = "0700";
      }
      {
        directory = "/var/cache/jellyfin";
        user = "jellyfin";
        group = "jellyfin";
        mode = "0700";
      }
    ];
  };
}
