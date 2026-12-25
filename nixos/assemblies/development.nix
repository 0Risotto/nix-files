# assemblies/development.nix — editors and developer tooling.
{
  nixos = {
    imports = [
      ../units/nixos/services/t3code-remote.nix
    ];
  };

  home = {
    imports = [
      ../units/home/editors/zed.nix
      ../units/home/editors/emacs.nix
      ../units/home/editors/neovim.nix
      ../units/home/apps/dev-packages.nix
      ../units/home/apps/claude-code.nix
    ];
  };
}
