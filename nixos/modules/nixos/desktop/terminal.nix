# modules/nixos/desktop/terminal.nix — kitty terminal wrapped with theme settings
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  wrap = inputs.nix-wrapper-modules.wrappers.kitty.wrap;
  inherit (config.my) constants;
in
{
  # mkBefore: Ryoku's runtime bundle also ships a plain kitty. The wrapped host
  # kitty must win the /run/current-system/sw/bin/kitty collision, or its
  # embedded config (font, shell = fish, keybindings) is shadowed.
  environment.systemPackages = lib.mkBefore [
    (wrap {
      inherit pkgs;

      font = {
        name = constants.theme.fonts.terminal;
        size = 11.0;
      };

      settings = {
        background_opacity = constants.theme.kitty.opacity;
        background_blur = constants.theme.kitty.backgroundBlur;
        confirm_os_window_close = 0;
        cursor_shape = "beam";
        cursor_trail = 1;
        shell = "fish";
        window_margin_width = constants.theme.kitty.windowMargin;
      };

      keybindings = {
        "ctrl+c" = "copy_or_interrupt";
        "ctrl+0" = "change_font_size all 0";
        "ctrl+equal" = "change_font_size all +1";
        "ctrl+minus" = "change_font_size all -1";
        "ctrl+plus" = "change_font_size all +1";
        "ctrl+underscore" = "change_font_size all -1";
        "ctrl+kp_0" = "change_font_size all 0";
        "ctrl+kp_add" = "change_font_size all +1";
        "ctrl+kp_subtract" = "change_font_size all -1";
        "page_up" = "scroll_page_up";
        "page_down" = "scroll_page_down";
      };

      extraConfig = ''
        include ${config.my.host.homeDirectory}/.config/kitty/current-theme.conf
      '';
    })
  ];
}
