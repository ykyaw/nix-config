{
  flake.modules.nixos.arr =
    { config, pkgs, ... }:
    let
      stateDir = "/var/lib/arr";
      envFile = config.sops.templates."arr.env".path;

      arr = pkgs.writeShellScriptBin "arr" ''
        exec ${pkgs.docker}/bin/docker compose \
          --project-name arr \
          --project-directory ${stateDir} \
          --file ${./compose.yaml} \
          --env-file ${envFile} \
          "$@"
      '';

      secret = name: config.sops.placeholder."arr/${name}";
    in
    {
      virtualisation.docker.enable = true;
      environment.systemPackages = [ arr ];

      sops = {
        secrets = {
          "arr/wireguard_private_key" = { };
          "arr/sonarr_api_key" = { };
          "arr/radarr_api_key" = { };
          "arr/prowlarr_api_key" = { };
          "arr/jellyfin_api_key" = { };
          "arr/seerr_api_key" = { };
          "arr/bazarr_api_key" = { };
          "arr/qbittorrent_password" = { };
        };
        templates."arr.env" = {
          reloadUnits = [ "arr.service" ];
          content = ''
            PUID=1000
            PGID=100
            TZ=${config.time.timeZone}
            VPN_COUNTRIES=Germany,Netherlands,Switzerland
            RENDER_GID=${toString config.users.groups.render.gid}
            RECYCLARR_CONFIG=${./recyclarr.yaml}
            WIREGUARD_PRIVATE_KEY=${secret "wireguard_private_key"}
            SONARR_API_KEY=${secret "sonarr_api_key"}
            RADARR_API_KEY=${secret "radarr_api_key"}
            PROWLARR_API_KEY=${secret "prowlarr_api_key"}
            JELLYFIN_API_KEY=${secret "jellyfin_api_key"}
            SEERR_API_KEY=${secret "seerr_api_key"}
            BAZARR_API_KEY=${secret "bazarr_api_key"}
            QBITTORRENT_PASSWORD=${secret "qbittorrent_password"}
            HOMEPAGE_SERVICES=${./homepage-services.yaml}
          '';
        };
      };

      systemd.services.arr = {
        description = "Arr stack (docker compose)";
        wantedBy = [ "multi-user.target" ];
        requires = [ "docker.service" ];
        after = [
          "docker.service"
          "network-online.target"
        ];
        wants = [ "network-online.target" ];
        unitConfig.RequiresMountsFor = [ "/data" ];
        reloadIfChanged = true;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStartPre = "${config.systemd.package}/bin/systemd-tmpfiles --create --prefix=${stateDir}";
          ExecStart = "${arr}/bin/arr up -d --remove-orphans";
          ExecReload = "${arr}/bin/arr up -d --remove-orphans";
          ExecStop = "${arr}/bin/arr down";
          TimeoutStartSec = "15min"; # first start pulls all images
        };
      };

      systemd.tmpfiles.rules = map (d: "d ${stateDir}/${d} 0755 thatoe users - -") [
        ""
        "config"
        "config/gluetun"
        "config/qbittorrent"
        "config/prowlarr"
        "config/sonarr"
        "config/radarr"
        "config/bazarr"
        "config/recyclarr"
        "config/seerr"
        "config/homepage"
        "config/jellyfin"
        "cache"
        "cache/jellyfin"
      ];

      environment.persistence."/persist".directories = [
        stateDir
        "/var/lib/docker"
      ];

      networking.firewall = {
        allowedTCPPorts = [ 8096 ];
        allowedUDPPorts = [
          1900
          7359
        ];
      };
    };
}
