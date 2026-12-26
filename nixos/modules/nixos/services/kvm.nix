# modules/nixos/services/kvm.nix — minimal libvirt/QEMU backend for GNOME Boxes.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hardware.kvm;
  allUsers = lib.unique ([ config.my.host.username ] ++ builtins.attrNames config.my.host.users);
in
{
  virtualisation.libvirtd = lib.mkIf cfg {
    enable = true;
    qemu.package = pkgs.qemu_kvm;
  };

  users.users = lib.genAttrs allUsers (_: {
    extraGroups = lib.mkIf cfg [ "libvirtd" ];
  });
}
