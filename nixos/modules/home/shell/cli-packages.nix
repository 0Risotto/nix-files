# modules/home/shell/cli-packages.nix — core user CLI tools
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    git
    nodejs
    pnpm
    gh
    eza
    bat
    fastfetch
    lazygit
    just
    fzf
    zoxide
    herdr
  ];
}
