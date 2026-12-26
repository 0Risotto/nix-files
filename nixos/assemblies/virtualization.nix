# assemblies/virtualization.nix — libvirt/KVM and VM management.
{
  nixos = {
    imports = [
      ../units/nixos/services/docker.nix
      ../units/nixos/services/kvm.nix
      ../units/nixos/services/waydroid.nix
    ];
    my = {
      hardware.kvm = true;
      services.docker = true;
      services.waydroid = true;
    };
  };

  home = {
    imports = [ ../units/home/apps/virtualization.nix ];
  };
}
