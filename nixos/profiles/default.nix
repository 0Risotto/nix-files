# profiles/default.nix — helpers for loading profile compositions.
# Every profile file exports { nixos = <module>; home = <module>; }.
let
  # Load profile files by name (e.g. [ "desktop" "gaming" ]).
  load = names: map (name: import (./. + "/${name}.nix")) names;
in
{
  # System modules every host gets, regardless of selected profiles.
  baseNixos = [
    ../modules/nixos/core/base.nix
    ../modules/nixos/core/apps.nix
    ../modules/nixos/core/home-manager.nix
    ../modules/nixos/hardware/kernel.nix
    ../modules/nixos/hardware/filesystems.nix
    ../modules/nixos/hardware/memory.nix
    ../modules/nixos/hardware/efi.nix
    ../modules/nixos/hardware/audio.nix
    ../modules/nixos/hardware/nvidia.nix
    ../modules/nixos/hardware/intel.nix
    ../modules/nixos/hardware/thermal.nix
    ../modules/nixos/services/nh.nix
  ];

  # Home modules every user gets, regardless of selected profiles.
  baseHome = [
    ../modules/home/session/base.nix
    ../modules/home/shell/cli-packages.nix
    ../modules/home/shell/herdr.nix
    ../modules/home/shell/starship.nix
  ];

  inherit load;

  nixos = names: map (a: a.nixos) (load names);

  home = names: map (a: a.home or { }) (load names);
}
