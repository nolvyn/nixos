{ inputs, ... }:
{
  # Paseo v0.15.4. Keep its own nixpkgs pin: npm dependency hashes depend on it.
  flake-file.inputs.paseo.url = "github:getpaseo/paseo/1c00b365c9e0b74c1580eba33d905d693125ae21";

  den.aspects.ai.provides.paseo = {
    nixos =
      {
        config,
        host,
        lib,
        ...
      }:
      {
        imports = [ inputs.paseo.nixosModules.default ];

        config = lib.mkMerge [
          {
            services.paseo = {
              enable = true;
              user = host.userName;
              group = config.users.users.${host.userName}.group;
              listenAddress = host.paseo.listenAddress;
              port = host.paseo.port;
              openFirewall = host.paseo.openFirewall;
              hostnames = host.paseo.hostnames;
              relay.enable = host.paseo.relayEnable;
              # Do not use settings: its preStart overwrites mutable pairing/password config.
              environment = {
                # relay.enable alone only omits --no-relay; new homes opt out by default.
                PASEO_RELAY_ENABLED = if host.paseo.relayEnable then "true" else "false";
                PASEO_WEB_UI_ENABLED = if host.paseo.webUiEnable then "true" else "false";
              }
              // lib.optionalAttrs host.paseo.blorfBridge.enable {
                # Blorf coordinator bridge (temporary, until Paseo is retired).
                PASEO_BLORF_BRIDGE_DIR = host.paseo.blorfBridge.dir;
                NODE_OPTIONS = "--import=${host.paseo.blorfBridge.loader}";
              };
            };

            # A clean exit (e.g. a daemon restart from the app) must not leave Paseo stopped.
            systemd.services.paseo.serviceConfig.Restart = lib.mkForce "always";
          }
          (lib.optionalAttrs host.persistence.enable {
            # Includes config, pairing identity, agent/session state, logs and worktrees.
            # Upstream creates this directory privately; follow normal persistence conventions.
            environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [ ".paseo" ];

            # Also order live switches after the persistent directory is mounted.
            systemd.services.paseo.unitConfig.RequiresMountsFor = [
              config.services.paseo.dataDir
            ];
          })
        ];
      };

    darwin = {
      # Homebrew owns the desktop app and its bundled daemon; its native updater remains enabled.
      homebrew.casks = [ "paseo" ];
    };
  };
}
