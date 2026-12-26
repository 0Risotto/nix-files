# modules/home/desktop/desktop-apps.nix — workbench apps for the desktop session
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    vicinae

    # Communication
    signal-desktop
    (discord.override {
      withVencord = true;
    })
  ];
}
