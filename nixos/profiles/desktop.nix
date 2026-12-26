# profiles/desktop.nix — Wayland desktop: theme, Ryoku shell, terminals, apps.
{
  nixos = {
    imports = [
      ../modules/nixos/desktop/theme.nix
      ../modules/nixos/desktop/display-manager.nix
      ../modules/nixos/desktop/ryoku.nix
      ../modules/nixos/desktop/terminal.nix
      ../modules/nixos/desktop/image-search.nix
      ../modules/nixos/services/flatpak.nix
    ];

    my.desktop = {
      displayManager = true;
      ryoku = true;
    };
    my.services.flatpak = true;
  };

  home = {
    imports = [
      ../modules/home/desktop/desktop-apps.nix
      ../modules/home/desktop/ryoku
      ../modules/home/desktop/gtk.nix
    ];
  };
}
