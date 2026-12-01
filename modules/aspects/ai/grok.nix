{ den, inputs, ... }:
{
  den.aspects.ai.provides.grokCli = {
    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      lib.mkMerge [
        {
          environment.systemPackages = [
            inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.grok
          ];
        }
        (lib.optionalAttrs host.persistence.enable {
          environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
            ".grok"
          ];
        })
      ];

    darwin =
      { pkgs, ... }:
      {
        # Numtide's own build is a binary substitute; the shared-nixpkgs overlay would compile on the Mac.
        environment.systemPackages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.grok
        ];
      };
  };

  den.aspects.ai.provides.grokDesktop = {
    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      lib.mkMerge [
        {
          environment.systemPackages = [
            pkgs.llm-agents.grok-bot
          ];
        }
        (lib.optionalAttrs host.persistence.enable {
          environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
            ".config/Grok Bot"
            ".grokbot"
          ];
        })
      ];
  };

  den.aspects.ai.provides.grok = {
    includes = with den.aspects.ai; [
      grokCli
      grokDesktop
    ];
  };
}
