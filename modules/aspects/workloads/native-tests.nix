{ den, ... }:
{
  # Native GUI test runtime libraries (Slint/Winit/Skia/Qt) without a desktop session.
  den.aspects.workload.provides.nativeTests = {
    includes = [ den.aspects.workload.virtualDisplay ];

    nixos =
      { pkgs, ... }:
      {
        programs.nix-ld = {
          enable = true;
          libraries = with pkgs; [
            dbus
            openssl
            stdenv.cc.cc.lib
            systemdLibs
            zlib
          ];
        };

        environment.etc."worker-capabilities.d/native-tests".text = "native-tests\n";
      };
  };
}
