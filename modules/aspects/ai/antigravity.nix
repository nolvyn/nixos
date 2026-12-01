{ inputs, ... }:
{
  den.aspects.ai.provides.antigravity = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
          ".gemini"
        ];
      };

    homeManager =
      { pkgs, ... }:
      {
        programs.antigravity-cli = {
          enable = true;
          package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli;

          # Merge into a writable settings.json so agy can rewrite it. A read-only link blocked Home Manager
          # activation at boot and left the entire home unconfigured.
          mutableSettings = true;

          settings = {
            colorScheme = "dark";
          };

          permissions = {
            allow = [ "command(*)" ];
          };
        };
      };
  };
}
