# profiles/development.nix — editors and developer tooling.
{
  nixos = {
    imports = [
      ../modules/nixos/services/t3code-remote.nix
    ];
  };

  home = {
    imports = [
      ../modules/home/editors/zed.nix
      ../modules/home/editors/emacs.nix
      ../modules/home/editors/neovim.nix
      ../modules/home/apps/dev-packages.nix
      ../modules/home/apps/claude-code.nix
    ];
  };
}
