# A network namespace whose only route to the internet is a ProtonVPN
# WireGuard tunnel. Anything put inside it (qBittorrent) can't leak when the
# tunnel drops (there is simply no other route) and nothing outside it
# (Steam, games, the browser) is affected at all.
#
# Secret: a Proton WireGuard config downloaded from account.proton.me with
# "NAT-PMP (Port Forwarding)" ticked and a P2P server chosen, pasted whole
# into secrets.yaml under the key `proton-wg`.
{ inputs, ... }: {
  flake.modules.nixos.media = { config, ... }: {
    imports = [ inputs.vpn-confinement.nixosModules.default ];

    sops.secrets.proton-wg = { };

    vpnNamespaces.proton = {
      enable = true;
      wireguardConfigFile = config.sops.secrets.proton-wg.path;
      # Who may open the web UIs mapped below (besides the host itself).
      allowedIngress = [ config.media.lanSubnet ];
      # Host port -> namespace port, so http://<desktop-ip>:8080 reaches qBittorrent.
      portMappings = [
        {
          from = 8080;
          to = 8080;
        }
      ];
    };
  };
}
