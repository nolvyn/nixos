{ ... }:
{
  # PLACEHOLDER: Replace this file with actual hardware discovery on this machine
  # (`nixos-generate-config --show-hardware-config` or `nixos-facter`) before building/installing.
  # Do not assume NVMe device names, PCI/USB kernel modules, or partition UUIDs ahead of discovery.
  den.aspects.Mercury = {
    nixos =
      {
        config,
        lib,
        modulesPath,
        ...
      }:
      {
        imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

        # PLACEHOLDER kernel modules — populate from target hardware discovery.
        boot.initrd.availableKernelModules = [ ];
        boot.initrd.kernelModules = [ ];
        boot.kernelModules = [ ];
        boot.extraModulePackages = [ ];

        # PLACEHOLDER filesystems — replace with discovered UUIDs/labels (or chosen storage policy).
        fileSystems."/" = {
          device = "/dev/disk/by-label/PLACEHOLDER-ROOT";
          fsType = "ext4";
        };

        fileSystems."/boot" = {
          device = "/dev/disk/by-label/PLACEHOLDER-BOOT";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };

        swapDevices = [ ];

        nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
        # PLACEHOLDER CPU microcode — confirm the CPU vendor during discovery.
        hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
      };
  };
}
