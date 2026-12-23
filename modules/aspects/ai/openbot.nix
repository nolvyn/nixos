{ inputs, ... }:
{
  flake-file.inputs.openbot = {
    url = "github:openbot-hub/openbot";
    inputs.nixpkgs.follows = "unstable";
  };

  den.aspects.ai.provides.openbot = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
          {
            directory = ".config/OpenBot";
            mode = "0700";
          }
          {
            directory = "OpenBot";
            mode = "0700";
          }
        ];
      };

    homeManager =
      { lib, pkgs, ... }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        home.packages = [ inputs.openbot.packages.${pkgs.stdenv.hostPlatform.system}.openbot ];
      };
  };
}
