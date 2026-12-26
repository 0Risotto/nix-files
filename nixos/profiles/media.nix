# profiles/media.nix — media and entertainment.
{
  nixos = { };

  home = {
    imports = [ ../modules/home/apps/media.nix ];
  };
}
