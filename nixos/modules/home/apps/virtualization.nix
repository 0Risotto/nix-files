# modules/home/apps/virtualization.nix — GNOME Boxes VM viewer.
{ pkgs, ... }:
{
  home.packages = [ pkgs.gnome-boxes ];
}
