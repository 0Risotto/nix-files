# modules/home/desktop/gtk.nix — GTK theme, dconf and file-bookmarks
{
  config,
  my,
  ...
}:
let
  theme = my.constants.theme;
in
{
  dconf.enable = true;

  xdg.configFile."gtk-3.0/bookmarks".text = ''
    file://${config.home.homeDirectory}/Documents
    file://${config.home.homeDirectory}/Downloads
    file://${config.home.homeDirectory}/Music
    file://${config.home.homeDirectory}/Pictures
    file://${config.home.homeDirectory}/Videos
    file://${config.home.homeDirectory}/Projects
  '';

  gtk = {
    enable = true;

    theme = {
      name = theme.gtk.theme;
    };

    iconTheme = {
      name = theme.icons.name;
    };

    cursorTheme = {
      name = theme.cursor.name;
      size = theme.cursor.size;
    };

    font.name = theme.fonts.gtk;
  };
}
