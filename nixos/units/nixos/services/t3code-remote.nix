# units/nixos/services/t3code-remote.nix — LAN access to T3 Code's local server.
# T3 Code's desktop server listens on 0.0.0.0:3773 when Network access is enabled;
# NixOS's firewall drops inbound TCP by default, so LAN devices cannot reach it.
{ ... }:
{
  networking.firewall.allowedTCPPorts = [ 3773 ];
}
