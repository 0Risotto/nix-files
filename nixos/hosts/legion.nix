# hosts/legion.nix — legion facts + machine-level modules.
# Composition (profiles) lives in data/hosts/legion.nix.
{ lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  my.host = import ../data/hosts/legion.nix;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
