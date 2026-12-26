# profiles/gaming.nix — gaming stack.
{
  nixos = {
    imports = [
      ../modules/nixos/services/scx.nix
      ../modules/nixos/services/gaming.nix
    ];

    my.services.scx = true;
  };

  home = {
    imports = [
      ../modules/home/apps/gaming.nix
    ];
  };
}
