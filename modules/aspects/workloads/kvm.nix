{ ... }:
{
  # Hardware virtualization capability for VMs, NixOS VM tests, and Android emulator acceleration.
  den.aspects.workload.provides.kvm = {
    nixos =
      { host, pkgs, ... }:
      {
        users.users.${host.userName}.extraGroups = [ "kvm" ];

        environment.systemPackages = [ pkgs.qemu_kvm ];

        environment.etc."worker-capabilities.d/kvm".text = "kvm\n";
      };
  };
}
