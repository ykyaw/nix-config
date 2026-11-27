{
  flake.modules.nixos.media = { config, lib, pkgs, ... }:
    let
      ns = "proton";
      wgIf = "${ns}0";
      webuiPort = 8080;
      nsCfg = config.vpnNamespaces.${ns};
    in
    {
      services.qbittorrent = {
        enable = true;
        group = "media";
        inherit webuiPort;
        serverConfig = {
          LegalNotice.Accepted = true;
          BitTorrent.Session = {
            DefaultSavePath = "${config.media.root}/torrents";
            # Belt and braces on top of the namespace: bind to the tunnel only.
            Interface = wgIf;
            InterfaceName = wgIf;
            QueueingSystemEnabled = true;
          };
          Preferences.WebUI = {
            # Lets the port-forward helper below call the API from inside the
            # namespace without a password.
            LocalHostAuth = false;
            # Host (via the bridge) and LAN can use the web UI without login.
            # serverConfig is rewritten on every start, so a password set in
            # the UI wouldn't stick; add Password_PBKDF2 here if you want one.
            AuthSubnetWhitelistEnabled = true;
            AuthSubnetWhitelist = "${nsCfg.bridgeAddress}/32, ${config.media.lanSubnet}";
          };
        };
      };

      systemd.services.qbittorrent = {
        vpnConfinement = {
          enable = true;
          vpnNamespace = ns;
        };
        unitConfig.RequiresMountsFor = [ config.media.root ];
        serviceConfig.UMask = lib.mkForce "0002";
      };

      # ProtonVPN hands out a random forwarded port over NAT-PMP that must be
      # renewed every 60s. Renew it, open it on the tunnel interface, and tell
      # qBittorrent to listen on it. Without this you can still download, but
      # you're unconnectable (slow on private trackers, few peers).
      systemd.services.proton-port-forward = {
        description = "ProtonVPN NAT-PMP port forwarding for qBittorrent";
        wantedBy = [ "multi-user.target" ];
        after = [ "qbittorrent.service" ];
        wants = [ "qbittorrent.service" ];
        vpnConfinement = {
          enable = true;
          vpnNamespace = ns;
        };
        path = with pkgs; [
          libnatpmp
          curl
          iptables
          gawk
        ];
        serviceConfig = {
          Restart = "always";
          RestartSec = 15;
        };
        script = ''
          set -u
          while true; do
            natpmpc -a 1 0 udp 60 -g 10.2.0.1 > /dev/null
            port=$(natpmpc -a 1 0 tcp 60 -g 10.2.0.1 | awk '/Mapped public port/ { print $4; exit }')
            if [ -z "$port" ]; then
              echo "NAT-PMP request failed; is port forwarding enabled in the WireGuard config?" >&2
              exit 1
            fi

            for proto in tcp udp; do
              iptables -C INPUT -i ${wgIf} -p "$proto" --dport "$port" -j ACCEPT 2> /dev/null \
                || iptables -I INPUT -i ${wgIf} -p "$proto" --dport "$port" -j ACCEPT
            done

            curl -fsS --max-time 5 \
              --data-urlencode "json={\"listen_port\":$port,\"random_port\":false,\"upnp\":false}" \
              http://127.0.0.1:${toString webuiPort}/api/v2/app/setPreferences \
              || echo "qBittorrent not answering yet; retrying" >&2

            sleep 45
          done
        '';
      };

      environment.persistence."/persist".directories = [
        {
          directory = "/var/lib/qBittorrent";
          user = "qbittorrent";
          group = "media";
          mode = "0750";
        }
      ];
    };
}
