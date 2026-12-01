{ den, ... }:
{
  # Runtime libraries for headless Chromium / Playwright browser tests without desktop apps.
  den.aspects.workload.provides.headlessBrowser = {
    includes = [ den.aspects.workload.virtualDisplay ];

    nixos =
      { pkgs, ... }:
      {
        programs.nix-ld = {
          enable = true;
          libraries = with pkgs; [
            alsa-lib
            at-spi2-atk
            at-spi2-core
            atk
            cairo
            cups
            dbus
            expat
            glib
            gtk3
            libdrm
            nspr
            nss
            pango
            xorg.libXcomposite
            xorg.libXdamage
            xorg.libXext
            xorg.libXfixes
            xorg.libxcb
          ];
        };

        environment.etc."worker-capabilities.d/headless-browser".text = "headless-browser\n";
      };
  };
}
