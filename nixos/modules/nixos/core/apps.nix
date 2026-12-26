# modules/nixos/core/apps.nix — baseline system applications
{ pkgs, ... }:
let
  policy = import ../../../lib/nixpkgs.nix;
in
{
  programs.firefox.enable = true;

  nixpkgs.config = policy.config;
  nixpkgs.overlays = policy.overlays;

  environment.systemPackages = with pkgs; [
    chromium
    nushell
    stow
  ];
}
