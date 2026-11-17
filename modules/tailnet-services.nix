# Expose local web services on the tailnet, each as its own Tailscale node
# with its own MagicDNS name (https://<name>.<tailnet>.ts.net), via tsnsrv.
#
# Per service, in the host config:
#
#   services.tsnsrv.services.jellyfin.toURL = "http://127.0.0.1:8096";
#
# tsnsrv terminates HTTPS with a Tailscale-issued cert and reverse-proxies to
# the upstream, adding X-Tailscale-User-* identity headers. Upstreams should
# listen on localhost only; the tailnet node is the only way in.
#
# One-time tailnet setup (admin console):
#   1. DNS: MagicDNS + HTTPS Certificates enabled.
#   2. Access controls: declare the tag and let members reach it, e.g.
#        "tagOwners": { "tag:services": ["autogroup:admin"] },
#        "grants":    [{ "src": ["autogroup:member"], "dst": ["tag:services"], "ip": ["443"] }]
#   3. Settings → OAuth clients: create one with the `auth_keys` write scope
#      and tag `tag:services`. OAuth secrets don't expire (unlike auth keys),
#      so adding a new service later doesn't need a fresh key.
#   4. On the host:
#        sudo install -Dm600 /dev/stdin /var/lib/tsnsrv/authkey <<< 'tskey-client-...'
{ inputs, ... }:

{
  imports = [ inputs.tsnsrv.nixosModules.default ];

  services.tsnsrv = {
    enable = true;
    defaults = {
      authKeyPath = "/var/lib/tsnsrv/authkey";
      # Required when authKeyPath holds an OAuth client secret. Tagged nodes
      # also don't hit node-key expiry, which suits always-on services.
      tags = [ "tag:services" ];
    };
  };
}
