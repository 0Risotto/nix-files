# modules/home/editors/neovim.nix — LazyVim configuration.
# Config files are symlinked from the store; lazy.nvim installs plugins at
# runtime under ~/.local/share/nvim and keeps writing lazy-lock.json into
# ~/.config/nvim, which stays a real writable directory.
{ lib, pkgs, ... }:
let
  cfg = ./nvim;
  files = map (path: lib.removePrefix "${toString cfg}/" (toString path)) (lib.fileset.toList cfg);
in
{
  home.packages = [ pkgs.neovim ];

  xdg.configFile = builtins.listToAttrs (
    map (path: {
      name = "nvim/${path}";
      value.source = cfg + "/${path}";
    }) files
  );
}
