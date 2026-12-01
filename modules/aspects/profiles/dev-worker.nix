{ den, ... }:
{
  # Headless development worker profile: direnv + nix-direnv for project dev shells,
  # Nix build limits, OOM/slice protection, and declared worker capacity metadata.
  den.aspects.devWorker = {
    includes = with den.aspects; [
      base
      fish
    ];

    nixos =
      { host, lib, ... }:
      let
        workerLimits = {
          role = "headless-worker";
          memoryBudgetGiB = host.worker.memoryBudgetGiB;
          cpuThreads = host.worker.cpuThreads;
          concurrency = {
            light = host.worker.lightConcurrency;
            medium = host.worker.mediumConcurrency;
            heavy = host.worker.heavyConcurrency;
          };
          nix = {
            maxJobs = host.nix.maxJobs;
            cores = host.nix.cores;
          };
        };
      in
      {
        nix = {
          daemonCPUSchedPolicy = "idle";
          daemonIOSchedClass = "idle";
          settings = {
            builders-use-substitutes = true;
            trusted-users = [
              "root"
              "@wheel"
            ];
          };
        };

        services.earlyoom = {
          enable = true;
          freeMemThreshold = 5;
          freeSwapThreshold = 10;
        };

        programs.nix-ld.enable = lib.mkDefault true;

        systemd.slices."user-${toString host.worker.userSliceUid}" =
          lib.mkIf (host.worker.userSliceMemoryHigh != null || host.worker.userSliceMemoryMax != null)
            {
              sliceConfig =
                lib.optionalAttrs (host.worker.userSliceMemoryHigh != null) {
                  MemoryHigh = host.worker.userSliceMemoryHigh;
                }
                // lib.optionalAttrs (host.worker.userSliceMemoryMax != null) {
                  MemoryMax = host.worker.userSliceMemoryMax;
                };
            };

        environment.etc."worker-limits.json".text = builtins.toJSON workerLimits;
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        projectsDirectory = "${config.home.homeDirectory}/projects";
        linuxSessionVariables = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
          REQUESTS_CA_BUNDLE = "/etc/ssl/certs/ca-certificates.crt";
          UV_SYSTEM_CERTS = "true";
        };
      in
      {
        home.activation.ensureProjectsDirectory = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          projectsDirectory=${lib.escapeShellArg projectsDirectory}

          if [[ -e "$projectsDirectory" && ! -d "$projectsDirectory" ]]; then
            printf >&2 'error: refusing to replace non-directory projects path: %s\n' "$projectsDirectory"
            exit 1
          fi

          run ${pkgs.coreutils}/bin/mkdir -p "$projectsDirectory"
        '';

        # Keep language toolchains in project devShells; ship only lightweight coordination/MCP runtimes.
        home.packages = with pkgs; [
          nixd
          nixfmt
          nodejs
          python3
          uv
        ];

        home.sessionVariables = linuxSessionVariables;
        systemd.user.sessionVariables = linuxSessionVariables;

        programs.direnv = {
          enable = true;
          nix-direnv.enable = true;
        };
      };
  };
}
