{ ... }:
{
  # Headless virtual display + graphical runtime libraries without a desktop environment or display manager.
  den.aspects.workload.provides.virtualDisplay = {
    nixos =
      { pkgs, ... }:
      {
        hardware.graphics.enable = true;

        fonts = {
          enableDefaultPackages = false;
          packages = with pkgs; [
            dejavu_fonts
            noto-fonts
          ];
        };

        environment.systemPackages = with pkgs; [
          weston
          wlr-randr
          xvfb-run
        ];

        programs.nix-ld = {
          enable = true;
          libraries = with pkgs; [
            fontconfig
            freetype
            libGL
            libglvnd
            libxkbcommon
            mesa
            vulkan-loader
            wayland
            xorg.libX11
            xorg.libXcursor
            xorg.libXi
            xorg.libXrandr
          ];
        };

        environment.etc."worker-capabilities.d/virtual-display".text = "virtual-display\n";
      };
  };
}
