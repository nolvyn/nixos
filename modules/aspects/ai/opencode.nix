{ inputs, ... }:
let
  sharedMcpServers = import ./_mcp-servers.nix;
in
{
  den.aspects.ai.provides.opencode = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
          ".config/opencode"
          ".local/share/opencode"
        ];
      };

    homeManager =
      { pkgs, ... }:
      {
        programs.opencode = {
          enable = true;
          package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
          # enableMcpIntegration = true;
          tui.theme = "system";

          settings = {
            autoupdate = false;
            /*
              mcp =
              builtins.mapAttrs
                (_: server: {
                  type = "local";
                  command = [ server.command ] ++ server.args;
                  enabled = true;
                })
                {
                  inherit (sharedMcpServers)
                    cloudflare-docs
                    stripe
                    supabase
                    ;
                };
            */

            permission = {
              edit = "allow";
              webfetch = "allow";
              websearch = "allow";
              "mcp-nixos_*" = "allow";

              read = {
                "*" = "allow";
              };

              bash = {
                "*" = "allow";
              };
            };
          };
        };
      };
  };
}
