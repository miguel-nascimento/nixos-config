# Caddy gives the house services names on miguelnascimento.dev. The DNS records
# point at this Mac's LAN address (192.168.31.207), reachable at home and, away,
# through the router's subnet route on the personal tailnet. The certificates
# come from Let's Encrypt through Cloudflare's DNS (DNS-01), so nothing has to
# be reachable from the internet.
#
# Caddy runs as the user, so it listens on 127.0.0.1; haproxy (home-relay.nix)
# takes the LAN's port 443 and passes it through as raw TCP with the client's
# address (TLS still ends in Caddy).
{
  config,
  pkgs,
  lib,
  inputs,
  user,
  ...
}:
let
  httpsPort = 8443;

  caddy = pkgs.caddy.withPlugins {
    plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
    hash = "sha256-rpvV/CHi6aqTqJbMtoSDuOUIENkhOdXwbOiXtOkJEmw=";
  };

  caddyfile = pkgs.writeText "Caddyfile" ''
    {
      admin off
      https_port ${toString httpsPort}
      auto_https disable_redirects
      # Tailscale says who the client is (PROXY protocol), so the X-Forwarded-For
      # sent upstream carries the tailnet IP and not 127.0.0.1
      servers {
        listener_wrappers {
          proxy_protocol {
            allow 127.0.0.1/32
          }
          tls
        }
      }
    }

    (tailnet) {
      bind 127.0.0.1
      tls {
        dns cloudflare {env.CF_API_TOKEN}
        resolvers 1.1.1.1
        # Caddy's own check that the challenge record is visible never passes
        # (the record is: verified with dig), so wait a fixed time instead
        propagation_delay 30s
        propagation_timeout -1
      }
    }

    casa.miguelnascimento.dev {
      import tailnet
      reverse_proxy 127.0.0.1:8123
    }

    # CouchDB for Obsidian LiveSync (obsidian-livesync.nix); its changes feed
    # is a long poll, so responses stream through as they come
    notes.miguelnascimento.dev {
      import tailnet
      reverse_proxy 127.0.0.1:5984 {
        flush_interval -1
      }
    }

    atuin.miguelnascimento.dev {
      import tailnet
      reverse_proxy 127.0.0.1:8888
    }

    # Mingas memory, the agents' memory server (mingas-memory.nix)
    memory.miguelnascimento.dev {
      import tailnet
      reverse_proxy 127.0.0.1:8890
    }
  '';

  start = pkgs.writeShellScript "caddy" ''
    CF_API_TOKEN="$(cat ${config.age.secrets.cloudflare-dns.path})"
    export CF_API_TOKEN
    exec ${caddy}/bin/caddy run --config ${caddyfile} --adapter caddyfile
  '';
in
{
  # Cloudflare API token: Zone Read + DNS Edit on miguelnascimento.dev
  age.secrets.cloudflare-dns = {
    file = "${inputs.self}/secrets/cloudflare-dns.age";
    owner = user;
  };

  launchd.user.agents.caddy.serviceConfig = {
    ProgramArguments = [ "${start}" ];
    RunAtLoad = true;
    KeepAlive = true;
    StandardOutPath = "/Users/${user}/Library/Logs/caddy.log";
    StandardErrorPath = "/Users/${user}/Library/Logs/caddy.log";
  };

}
