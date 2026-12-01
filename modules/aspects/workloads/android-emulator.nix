{ den, ... }:
{
  # Headless Android emulator capability (requires KVM + virtual display + generous RAM/disk).
  den.aspects.workload.provides.androidEmulator = {
    includes = with den.aspects.workload; [
      kvm
      virtualDisplay
    ];

    nixos =
      { pkgs, ... }:
      {
        programs.adb.enable = true;
        services.udev.packages = [ pkgs.android-udev-rules ];

        programs.nix-ld = {
          enable = true;
          libraries = with pkgs; [
            alsa-lib
            libGL
            libpulseaudio
            libxkbcommon
            ncurses5
            nspr
            nss
            stdenv.cc.cc.lib
            vulkan-loader
            xorg.libX11
            xorg.libXext
            xorg.libxcb
            zlib
          ];
        };

        environment.etc."worker-capabilities.d/android-emulator".text = "android-emulator\n";
      };
  };
}
