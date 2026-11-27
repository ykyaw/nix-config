# The *arr apps run natively on the host network. They only talk to indexers
# (via Prowlarr), to qBittorrent's API and to Jellyfin; the actual BitTorrent
# traffic is qBittorrent's, which is confined to the VPN.
#
# Web UIs (host only; the firewall keeps them off the LAN):
#   Sonarr   http://localhost:8989   Radarr   http://localhost:7878
#   Prowlarr http://localhost:9696   Bazarr   http://localhost:6767
#   Seerr    http://localhost:5055 (opened to the LAN for requests from phone/TV)
# qBittorrent download client in Sonarr/Radarr: host 192.168.15.1, port 8080.
{
  flake.modules.nixos.media = { config, lib, ... }:
    let
      mediaServices = [
        "sonarr"
        "radarr"
        "bazarr"
      ];
    in
    {
      services = {
        sonarr = {
          enable = true;
          group = "media";
        };
        radarr = {
          enable = true;
          group = "media";
        };
        bazarr = {
          enable = true;
          group = "media";
        };
        prowlarr.enable = true;
        # Cloudflare challenge solver some indexers need; add it in Prowlarr
        # as an indexer proxy at http://localhost:8191.
        flaresolverr.enable = true;
        # Request UI (successor of Jellyseerr), signs in with Jellyfin accounts.
        seerr = {
          enable = true;
          openFirewall = true;
        };
      };

      systemd.services = lib.genAttrs mediaServices (_: {
        unitConfig.RequiresMountsFor = [ config.media.root ];
        serviceConfig.UMask = lib.mkForce "0002";
      });

      environment.persistence."/persist".directories = map (name: {
        directory = "/var/lib/${name}";
        user = name;
        group = "media";
        mode = "0750";
      }) mediaServices;
    };
}
