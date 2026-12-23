{ den, inputs, ... }:
{
  # Opus 5.6 requires Claude Code 2.1.354. Keep the other agent packages on their shared pin.
  flake-file.inputs.llm-agents-claude = {
    url = "github:numtide/llm-agents.nix/895480bbad07199382a08d0224145b3a0a3e7e60";
    inputs = {
      bun2nix.follows = "llm-agents/bun2nix";
      flake-parts.follows = "llm-agents/flake-parts";
      nixpkgs.follows = "llm-agents/nixpkgs";
      systems.follows = "llm-agents/systems";
    };
  };

  den.aspects.ai.provides.claudeCli = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName} = {
          directories = [ ".claude" ];
          files = [ ".claude.json" ];
        };
      };

    homeManager =
      { pkgs, ... }:
      let
        agents = if pkgs.stdenv.hostPlatform.isLinux then inputs.llm-agents-claude else inputs.llm-agents;
      in
      {
        programs.claude-code = {
          enable = true;
          package = agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
          enableMcpIntegration = true;

          settings = {
            theme = "dark";
            alwaysThinkingEnabled = true;
            showTurnDuration = true;
            defaultMode = "default";
            remoteControlAtStartup = true;

            extraKnownMarketplaces = {
              "android-cli-plugin".source = {
                source = "directory";
                path = "${inputs.android-cli-plugin}";
              };
            };

            enabledPlugins = {
              "android-cli@android-cli-plugin" = true;
              "claude-security@claude-plugins-official" = true;
              "pr-review-toolkit@claude-plugins-official" = true;
              "sentry@claude-plugins-official" = true;
              "cloudflare@claude-plugins-official" = true;
              "code-simplifier@claude-plugins-official" = true;
              "code-review@claude-plugins-official" = true;
              # The Claude account also syncs a copy of this one; without this it loads anyway.
              "rust-analyzer-lsp@synced" = false;
              "security-guidance@claude-plugins-official" = true;
              "stripe@claude-plugins-official" = true;
              "supabase@claude-plugins-official" = true;
            };

            permissions = {
              allow = [
                "Bash(*)"
                "WebFetch(domain:*)"
                "WebSearch"
                "mcp__nixos__*"
              ];
            };
          };
        };
      };
  };

  den.aspects.ai.provides.claudeDesktop = {
    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      lib.mkMerge [
        {
          environment.systemPackages = [ pkgs.llm-agents.claude-desktop ];
        }
        (lib.optionalAttrs host.persistence.enable {
          environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
            {
              directory = ".config/Claude";
              mode = "0700";
            }
          ];
        })
      ];

    darwin = {
      homebrew.casks = [ "claude" ];
    };
  };

  den.aspects.ai.provides.claude = {
    includes = with den.aspects.ai; [
      claudeCli
      claudeDesktop
    ];
  };
}
