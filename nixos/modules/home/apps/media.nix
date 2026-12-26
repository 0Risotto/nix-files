# modules/home/apps/media.nix — media and entertainment
{ inputs, pkgs, ... }:
let
  # Upstream twatch predates nixpkgs forcing aws-lc-sys to link the system library.
  twatchd = (pkgs.callPackage "${inputs.twatch}/nix/package.nix" { }).overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.aws-lc ];
  });
  twatch = pkgs.callPackage "${inputs.twatch}/nix/electron.nix" { inherit twatchd; };
in
{
  home.packages = with pkgs; [
    spotify
    stremio-linux-shell
    vlc
    qbittorrent
    gthumb
    obs-studio
    twatch
  ];
}
