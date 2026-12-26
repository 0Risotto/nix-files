# modules/nixos/core/home-manager.nix — wires home-manager users
{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.my) host;
  primaryUser = host.username;
  extraUsers = lib.filterAttrs (name: _: name != primaryUser) host.users;

  mkUser = name: homeDirectory: {
    home = {
      username = name;
      inherit homeDirectory;
      inherit (host) stateVersion;
    };
  };
in
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";

    users = {
      ${primaryUser} = mkUser primaryUser host.homeDirectory;
    }
    // lib.mapAttrs (name: _: mkUser name "/home/${name}") extraUsers;

    extraSpecialArgs = {
      inherit inputs;
      inherit (config) my;
    };
  };
}
