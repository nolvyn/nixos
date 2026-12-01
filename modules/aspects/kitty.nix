{ lib, ... }:
{
  den.aspects.kitty = {
    homeManager =
      { pkgs, ... }:
      let
        isLinux = pkgs.stdenv.hostPlatform.isLinux;
      in
      {
        programs.kitty = {
          enable = true;
          font = {
            name = "JetBrains Mono Nerd Font";
            size = 12;
          };
          settings = {
            background_opacity = "0.85";
            shell_integration = "no-rc";
            remember_window_size = "no";
          };
          extraConfig = lib.optionalString isLinux "include colors.conf";
        };
      };
  };
}
