# For more information see https://nixos.wiki/wiki/Storage_optimization
{ ... }:
{
  den.aspects.optimizations = {
    nixos = { host, pkgs, ... }: {
      # Compressed swap headroom; capacity is logical, not reserved physical RAM.
      zramSwap = {
        enable = true;
        algorithm = "zstd";
        memoryMax = host.optimizations.zramMemoryMaxBytes;
      };

      nix.settings = {
        max-jobs = host.nix.maxJobs;
        cores = host.nix.cores;
        min-free = host.nix.minFreeGiB * 1024 * 1024 * 1024;
        max-free = host.nix.maxFreeGiB * 1024 * 1024 * 1024;
      };

      nix.optimise = {
        automatic = true;
        dates = [ "daily" ];
      };

      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          dates = "weekly";
          extraArgs = "--keep 10 --keep-since 20d";
        };
        flake = host.flakeDir;
      };

      services.journald.extraConfig = ''
        MaxRetentionSec=30day
      '';

      services.fwupd.enable = true; # Updates for certain hardware

      systemd.user.services.empty-trash = {
        description = "Empty trash files older than 30 days";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.trash-cli}/bin/trash-empty 30";
        };
      };

      systemd.user.timers.empty-trash = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "weekly";
          Persistent = true;
        };
      };

      environment.systemPackages = with pkgs; [
        trash-cli
      ];
    };
  };
}
