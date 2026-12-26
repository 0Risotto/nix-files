# profiles/vpn.nix — Cloudflare WARP tunnel client.
{
  nixos = {
    imports = [
      ../modules/nixos/services/warp.nix
    ];
    my.services.warp = true;
  };
}
