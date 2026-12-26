# flake-modules/hosts.nix — discovers hosts/*.nix and builds flake outputs.
# A host is a plain NixOS module that sets my.host; composition comes from
# my.host.profiles, loaded here (the composition root) to keep module
# imports independent of config.
{ self, inputs, ... }:
let
  hostsDir = ../hosts;
  nixpkgsPolicy = import ../lib/nixpkgs.nix;
  hostNames =
    let
      entries = builtins.readDir hostsDir;
      files = builtins.filter (n: entries.${n} == "regular") (builtins.attrNames entries);
      nixFiles = builtins.filter (n: builtins.match ".*\\.nix" n != null) files;
    in
    map (n: builtins.head (builtins.match "(.*)\\.nix" n)) nixFiles;

  profiles = import ../profiles;

  mkHost =
    name:
    let
      facts = import (../data/hosts + "/${name}.nix");
      selected = profiles.load (facts.profiles or [ ]);
    in
    {
      inherit name;
      value = inputs.nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          ../options
        ]
        ++ profiles.baseNixos
        ++ map (a: a.nixos) selected
        ++ [
          {
            # Profile home halves are shared by every user on the host.
            home-manager.sharedModules = profiles.baseHome ++ map (a: a.home or { }) selected;
          }
          (hostsDir + "/${name}.nix")
        ];
      };
    };

  mkHomeConfig =
    name:
    let
      facts = import (../data/hosts + "/${name}.nix");
      shared = import ../data/shared.nix;
    in
    {
      inherit name;
      value = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs {
          system = "x86_64-linux";
          inherit (nixpkgsPolicy) config overlays;
        };
        modules = [
          { home = { inherit (facts) username homeDirectory stateVersion; }; }
        ]
        ++ profiles.baseHome
        ++ profiles.home (facts.profiles or [ ]);
        extraSpecialArgs = {
          inherit inputs;
          my = {
            constants = shared;
            host = facts;
            system = {
              flakeDir = "${facts.homeDirectory}/${shared.identity.flakeSubpath}";
            };
          };
        };
      };
    };
in
{
  flake = {
    nixosConfigurations = builtins.listToAttrs (map mkHost hostNames);
    homeConfigurations = builtins.listToAttrs (map mkHomeConfig hostNames);
  };
}
