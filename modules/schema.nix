{ ... }:
{
  den.schema.host = { host, lib, ... }: {
    options = {
      userName = lib.mkOption {
        type = lib.types.str;
        default = "weeb";
      };

      flakeDir = lib.mkOption {
        type = lib.types.str;
        default =
          if host.class == "darwin" then "/Users/${host.userName}/nixos" else "/home/${host.userName}/nixos";
      };

      git = {
        userName = lib.mkOption {
          type = lib.types.str;
          default = "nolvyn";
        };
        userEmail = lib.mkOption {
          type = lib.types.str;
          default = "245221879+nolvyn@users.noreply.github.com";
        };
      };

      persistence = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        path = lib.mkOption {
          type = lib.types.str;
          default = "/persistent";
        };
      };

      ssh = {
        authorizedKeys = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
        };
        openFirewall = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        allowTailscale = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
      };

      optimizations = {
        zramMemoryMaxBytes = lib.mkOption {
          type = lib.types.int;
          default = 8 * 1024 * 1024 * 1024;
        };
      };

      nix = {
        maxJobs = lib.mkOption {
          type = lib.types.either lib.types.int lib.types.str;
          default = "auto";
        };
        cores = lib.mkOption {
          type = lib.types.int;
          default = 0;
        };
        minFreeGiB = lib.mkOption {
          type = lib.types.int;
          default = 100;
        };
        maxFreeGiB = lib.mkOption {
          type = lib.types.int;
          default = 200;
        };
      };

      paseo = {
        listenAddress = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 6767;
        };
        openFirewall = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        hostnames = lib.mkOption {
          type = lib.types.either (lib.types.enum [ true ]) (lib.types.listOf lib.types.str);
          default = [ ];
        };
        relayEnable = lib.mkOption {
          type = lib.types.bool;
          default = true;
        };
        webUiEnable = lib.mkOption {
          type = lib.types.bool;
          default = true;
        };
        blorfBridge = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
          dir = lib.mkOption {
            type = lib.types.str;
            default = "/home/${host.userName}/projects/business/.local/paseo-blorf-bridge";
          };
          loader = lib.mkOption {
            type = lib.types.str;
            default = "/home/${host.userName}/projects/business/shared/tools/paseo-blorf-loader.mjs";
          };
        };
      };

      worker = {
        memoryBudgetGiB = lib.mkOption {
          type = lib.types.int;
          default = 16;
        };
        cpuThreads = lib.mkOption {
          type = lib.types.int;
          default = 8;
        };
        lightConcurrency = lib.mkOption {
          type = lib.types.int;
          default = 4;
        };
        mediumConcurrency = lib.mkOption {
          type = lib.types.int;
          default = 2;
        };
        heavyConcurrency = lib.mkOption {
          type = lib.types.int;
          default = 1;
        };
        userSliceMemoryHigh = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
        userSliceMemoryMax = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
        userSliceUid = lib.mkOption {
          type = lib.types.int;
          default = 1000;
        };
      };
    };
  };
}
