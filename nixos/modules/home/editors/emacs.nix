# modules/home/editors/emacs.nix — Emacs with ripgrep and fd
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    emacs-pgtk
    ripgrep
    fd
  ];
}
