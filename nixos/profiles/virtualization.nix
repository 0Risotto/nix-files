# profiles/virtualization.nix — Docker plus GNOME Boxes (libvirt/QEMU backend).
{
  nixos = {
    imports = [
      ../modules/nixos/services/docker.nix
      ../modules/nixos/services/kvm.nix
    ];
    my = {
      hardware.kvm = true;
      services.docker = true;
    };
  };

  home = {
    imports = [ ../modules/home/apps/virtualization.nix ];
  };
}
