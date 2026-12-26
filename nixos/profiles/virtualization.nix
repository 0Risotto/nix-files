# profiles/virtualization.nix — libvirt/KVM and VM management.
{
  nixos = {
    imports = [
      ../modules/nixos/services/docker.nix
      ../modules/nixos/services/kvm.nix
      ../modules/nixos/services/waydroid.nix
    ];
    my = {
      hardware.kvm = true;
      services.docker = true;
      services.waydroid = true;
    };
  };

  home = {
    imports = [ ../modules/home/apps/virtualization.nix ];
  };
}
