# assemblies/gaming.nix — gaming stack.
{
  nixos = {
    imports = [
      ../units/nixos/services/scx.nix
      ../units/nixos/services/gaming.nix
    ];

    my.services.scx = true;
  };

  home = {
    imports = [
      ../units/home/apps/gaming.nix
    ];
  };
}
