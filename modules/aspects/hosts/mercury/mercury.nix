{ den, ... }:
{
  den.hosts.x86_64-linux.Mercury = {
    users.weeb = { };

    persistence.enable = false;

    ssh = {
      # PLACEHOLDER: add operator SSH public key(s) from the coordinator/workstation before first boot,
      # or seed /home/weeb/.ssh/authorized_keys during installation.
      authorizedKeys = [ ];
      allowTailscale = true;
      openFirewall = false;
    };

    paseo = {
      relayEnable = false;
      webUiEnable = false;
    };

    nix = {
      maxJobs = 2;
      cores = 4;
      minFreeGiB = 20;
      maxFreeGiB = 50;
    };

    worker = {
      memoryBudgetGiB = 16;
      cpuThreads = 8;
      lightConcurrency = 4;
      mediumConcurrency = 2;
      heavyConcurrency = 1;
      userSliceMemoryHigh = "12G";
      userSliceMemoryMax = "14G";
    };
  };

  den.aspects.Mercury = {
    includes = with den.aspects; [
      ai.cli
      ai.paseo
      devWorker
      laptopHeadless
      nixosHeadless
    ];
  };
}
