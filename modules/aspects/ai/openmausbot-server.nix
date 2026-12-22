{ inputs, ... }:
let
  release = import ./_openmausbot/release.nix;
  # The user unit the desktop app's SSH install writes.
  appUnit = "openmausbot-server.service";
in
{
  # Claude Code for this service only (Opus 5.6 needs 2.1.354+); everything else keeps the shared llm-agents pin.
  # Its inputs are the same revisions as the shared llm-agents ones, so they follow those.
  flake-file.inputs.llm-agents-openmausbot = {
    url = "github:numtide/llm-agents.nix/895480bbad07199382a08d0224145b3a0a3e7e60";
    inputs = {
      bun2nix.follows = "llm-agents/bun2nix";
      flake-parts.follows = "llm-agents/flake-parts";
      nixpkgs.follows = "llm-agents/nixpkgs";
      systems.follows = "llm-agents/systems";
    };
  };

  # Opt-in headless OpenMausBot server: an unprivileged boot service on loopback, without GUI parts.
  # Options: host.openmausbotServer in modules/schema.nix. Reuse and takeover: docs/openmausbot-server.md.
  den.aspects.ai.provides.openmausbotServer = {
    nixos =
      {
        config,
        host,
        lib,
        pkgs,
        utils,
        ...
      }:
      let
        cfg = host.openmausbotServer;
        package = pkgs.callPackage ./_openmausbot/server.nix { };
        claudeCode = inputs.llm-agents-openmausbot.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
        account = config.users.users.${cfg.user};
        hasProfile = (config.home-manager.users or { }) ? ${cfg.user};
        profile = config.home-manager.users.${cfg.user};
        # The desktop app's install folder ($HOME/.openmausbot-server by default) holds the data dir.
        root = dirOf cfg.dataDir;

        # The other provider CLIs as the user's Home Manager profile has them, behind a fixed path: an update
        # reaches new bot turns without restarting the server, and a missing one fails the build.
        providerClis = pkgs.runCommandLocal "openmausbot-server-provider-clis" { } ''
          mkdir -p "$out/bin"
          for command in ${lib.escapeShellArgs cfg.providerCommands}; do
            target=${profile.home.path}/bin/$command
            if [ ! -x "$target" ]; then
              echo "$command is not in the Home Manager profile of ${cfg.user}" >&2
              exit 1
            fi
            ln -s "$target" "$out/bin/$command"
          done
        '';

        # The user's slice, so its existing memory cap covers the server and its bots. Den leaves uid to NixOS, so
        # an undeclared one is the worker slice's; the start check refuses another.
        uid = if account.uid != null then account.uid else host.worker.userSliceUid;

        # Stay down (skipped, so not restarted) in the wrong slice, and for one listener while the app's user unit
        # is enabled or a port is taken.
        startCheck = pkgs.writeShellScript "openmausbot-server-start-check" ''
          if [ "$(${pkgs.coreutils}/bin/id -u)" != ${toString uid} ]; then
            echo "Not starting: ${cfg.user} is not uid ${toString uid}, the uid of user-${toString uid}.slice." >&2
            exit 1
          fi
          for link in "$HOME"/.config/systemd/user/*.wants/${appUnit}; do
            if [ -e "$link" ]; then
              echo "Not starting: the user unit ${appUnit} is enabled ($link). See docs/openmausbot-server.md." >&2
              exit 1
            fi
          done
          for port in ${toString cfg.port} ${toString cfg.webhookPort}; do
            if [ -n "$(${pkgs.iproute2}/bin/ss -Hltn "sport = :$port")" ]; then
              echo "Not starting: TCP port $port is already listening." >&2
              exit 1
            fi
          done
        '';

        # What "Your own server" checks before pairing instead of installing a second server: a real
        # app/<version> with the package, current -> app/<version>, the port file, and node/<pin>/bin with Node.js
        # plus the tools its reduced PATH lacks on NixOS. Only links and the port file are added or refreshed; an npm
        # install, a real current or someone else's file is kept.
        layout = pkgs.writeShellScript "openmausbot-server-desktop-layout" ''
          set -u
          umask 077
          PATH=${lib.makeBinPath [ pkgs.coreutils ]}
          root=${lib.escapeShellArg root}
          version=${lib.escapeShellArg package.version}
          warn() { echo "Desktop pairing layout: $*" >&2; }
          # Points $1 at $2 when it is missing, another store link or the system profile's command of its name;
          # anything else stays.
          storeLink() {
            if [ -L "$1" ]; then
              case $(readlink "$1") in
                "$2") ;;
                /nix/store/* | "/run/current-system/sw/bin/''${1##*/}") ln -sfn "$2" "$1" || warn "cannot update $1" ;;
                *) warn "kept $1, a link this step did not make" ;;
              esac
            elif [ ! -e "$1" ]; then
              ln -s "$2" "$1" || warn "cannot create $1"
            fi
          }

          app=$root/app/$version
          if [ -L "$app" ]; then
            warn "$app is a link; pairing needs a real folder there"
          elif mkdir -p "$app"; then
            storeLink "$app/node_modules" ${package}/lib/node_modules
          else
            warn "cannot create $app"
          fi

          if [ -L "$root/current" ]; then
            [ "$(readlink "$root/current")" = "app/$version" ] ||
              ln -sfn "app/$version" "$root/current" || warn "cannot point current at app/$version"
          elif [ -e "$root/current" ]; then
            warn "$root/current is not a link; pairing stops until it is moved away"
          else
            ln -s "app/$version" "$root/current" || warn "cannot create current"
          fi

          # Folders this step made for earlier versions (nothing but a node_modules link into the store) go.
          if [ "$(readlink "$root/current")" = "app/$version" ]; then
            for dir in "$root"/app/*; do
              [ "$dir" != "$app" ] && [ ! -L "$dir" ] && [ -L "$dir/node_modules" ] || continue
              case $(readlink "$dir/node_modules") in /nix/store/*) ;; *) continue ;; esac
              [ "$(ls -A "$dir")" = node_modules ] && rm "$dir/node_modules" && rmdir "$dir"
            done
          fi

          # A link here (say to a Node.js in the store) cannot also hold the tools: replace the link, not its target.
          # The tools are what the app's install script runs after its PATH reset.
          node=$root/node/${release.desktopSshNode}
          for dir in "$node" "$node/bin"; do
            if [ -L "$dir" ]; then rm "$dir" || warn "cannot replace the link $dir"; fi
          done
          if mkdir -p "$node/bin"; then
            storeLink "$node/bin/node" ${lib.getExe package.nodejs}
            for tool in cat cut ln mkdir mv rm tail tr; do
              storeLink "$node/bin/$tool" "${pkgs.coreutils}/bin/$tool"
            done
            storeLink "$node/bin/grep" ${lib.getExe pkgs.gnugrep}
          else
            warn "cannot create $node/bin"
          fi

          if [ "$(cat "$root/port" 2>/dev/null)" != ${toString cfg.port} ]; then
            { printf '%s\n' ${toString cfg.port} >"$root/port.tmp" && mv -f "$root/port.tmp" "$root/port"; } ||
              warn "cannot write $root/port"
          fi
        '';
      in
      lib.mkMerge [
        {
          assertions = [
            {
              assertion = hasProfile;
              message = "ai.openmausbotServer takes the provider CLIs from the Home Manager profile of ${cfg.user}, which has none.";
            }
            {
              assertion = account.linger == true;
              message = "ai.openmausbotServer runs in user-${toString uid}.slice, which logind stops at logout unless ${cfg.user} lingers.";
            }
          ];
        }
        (lib.mkIf hasProfile {
          environment.etc."openmausbot-server/bin".source = "${providerClis}/bin";

          systemd.services.openmausbot-server = {
            description = "OpenMausBot server (${cfg.label})";
            wantedBy = [ "multi-user.target" ];
            wants = [ "network-online.target" ];
            after = [
              "home-manager-${utils.escapeSystemdPath cfg.user}.service"
              "network-online.target"
            ];
            unitConfig.RequiresMountsFor = [ cfg.dataDir ];

            environment = {
              HOME = account.home;
              PATH = lib.mkForce (
                lib.concatStringsSep ":" [
                  "${claudeCode}/bin"
                  "/etc/openmausbot-server/bin"
                  "${profile.home.profileDirectory}/bin"
                  "/run/current-system/sw/bin"
                  "/run/wrappers/bin"
                ]
              );
              OMB_WEBHOOK_PORT = toString cfg.webhookPort;
              # Usage reporting off: usage data (which also turns off the engines' own telemetry) and the daily check-in.
              DO_NOT_TRACK = "1";
              OMB_DAILY_CHECKIN = "0";
              OMB_TELEMETRY = "0";
              # Opus 5.6 in MausBot's Claude list (needs the pinned Claude Code), compacted at the model's own window.
              ANTHROPIC_CUSTOM_MODEL_OPTION = "claude-opus-5-6";
              ANTHROPIC_CUSTOM_MODEL_OPTION_NAME = "Opus 5.6";
              OMB_CLAUDE_AUTOCOMPACT = "auto";
            };

            serviceConfig = {
              Type = "simple";
              User = cfg.user;
              Group = account.group;
              WorkingDirectory = "-${root}";
              ExecCondition = startCheck;
              # Pairing is a convenience: a layout problem is logged and never keeps the server down.
              ExecStartPre = lib.mkIf cfg.desktopLayout "-${layout}";
              # --local ignores remote access saved in the data dir: loopback only.
              ExecStart = utils.escapeSystemdExecArgs [
                (lib.getExe package)
                "serve"
                "--local"
                "--no-pair"
                "--label"
                cfg.label
                "--port"
                (toString cfg.port)
                "--data-dir"
                cfg.dataDir
              ];
              ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
              # As upstream's own unit: an in-app restart exits cleanly, 78 means it waits for a person.
              Restart = "always";
              RestartPreventExitStatus = 78;
              RestartSec = 3;
              KillMode = "mixed";
              TimeoutStopSec = 30;
              # In the user's slice like the app's user unit: one memory cap for the user, the server and its bots.
              Slice = "user-${toString uid}.slice";

              # Bots drive CLIs and builds as the user, so home stays writable; no setuid, no system writes,
              # a private /tmp. Device, namespace and syscall limits would break bwrap, Chrome and KVM tools.
              NoNewPrivileges = true;
              PrivateTmp = true;
              ProtectControlGroups = true;
              ProtectKernelLogs = true;
              ProtectKernelModules = true;
              ProtectKernelTunables = true;
              ProtectSystem = "strict";
              ReadWritePaths = [
                "-${cfg.dataDir}"
              ]
              ++ lib.optional cfg.desktopLayout "-${root}"
              ++ cfg.writablePaths;
              RestrictSUIDSGID = true;
              # Private files, as the app's own install makes them.
              UMask = "0077";
            };
          };
        })
      ];
  };
}
