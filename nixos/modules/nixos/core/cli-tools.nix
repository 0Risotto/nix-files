# modules/nixos/core/cli-tools.nix — system-wide terminal tools and prompt.
{ inputs, pkgs, ... }:
let
  wrap = inputs.nix-wrapper-modules.wrappers.starship.wrap;
in
{
  environment.systemPackages = with pkgs; [
    git
    pnpm
    lazygit
    just
    herdr
    ripgrep
    (wrap {
      inherit pkgs;
      settings = builtins.fromTOML (builtins.readFile ../../../data/starship.toml);
    })
  ];
}
