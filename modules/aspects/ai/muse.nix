{ inputs, ... }:
{
  den.aspects.ai.provides.muse = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
          ".config/muse"
          ".local/share/muse"
        ];
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.muse-code
        ];
      };
  };
}
