# modules/home/editors/emacs.nix — Emacs with ripgrep and fd
{ pkgs, ... }:
{
  home.packages = [
    pkgs.emacs-pgtk
  ];
}
