# modules/nixos/services/gaming.nix — Steam, GameMode and Steam hardware support.
_: {
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  hardware.steam-hardware.enable = true;
}
