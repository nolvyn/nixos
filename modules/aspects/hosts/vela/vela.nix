{ den, ... }:
{
  # Always-on headless build/agent worker (mini PC, wired Ethernet).
  den.hosts.x86_64-linux.Vela = {
    userName = "nolan";
    users.nolan = { };

    persistence.enable = false;

    ssh = {
      authorizedKeys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJyvLVR7jxAwGTVExXQvBcVz3AzXK+qyEd5fO/BX9TGN" ];
      allowTailscale = true;
      openFirewall = false;
    };

    paseo = {
      relayEnable = false;
      webUiEnable = false;
    };

    # 32 threads, 64 GB; conservative until measured under real jobs (see TODO.md).
    nix = {
      maxJobs = 6;
      cores = 16;
      minFreeGiB = 30;
      maxFreeGiB = 80;
    };

    worker = {
      memoryBudgetGiB = 40;
      cpuThreads = 32;
      lightConcurrency = 8;
      mediumConcurrency = 4;
      heavyConcurrency = 2;
      userSliceMemoryHigh = "54G";
      userSliceMemoryMax = "58G";
    };
  };

  den.aspects.Vela = {
    includes = with den.aspects; [
      ai.cli
      ai.paseo
      devWorker
      nixosHeadless
    ];

    nixos =
      {
        config,
        host,
        lib,
        pkgs,
        ...
      }:
      {
        # Remote updates from the workstation: root by key only.
        users.users.root.openssh.authorizedKeys.keys = host.ssh.authorizedKeys;
        services.openssh.settings.PermitRootLogin = lib.mkForce "prohibit-password";

        # Budget NVMe under heavy build churn: weekly trim let writes fall to ~7 MiB/s at 100% busy
        # (12-04); 3-hourly trim (at low I/O pressure, transient timer on the host) keeps the drive's free-block pool usable.
        services.fstrim.interval = "*-*-* 00/3:15:00";

        # Workers use the owner's gh sign-in for GitHub over HTTPS (no SSH key on this host).
        programs.git = {
          enable = true;
          config = {
            credential."https://github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
            url."https://github.com/".insteadOf = "git@github.com:";
          };
        };

        # Never saturate the home connection (owner games on it): cap Nix downloads.
        nix.settings.download-speed = 4096; # KiB/s, about 32 Mbit/s

        # Home Wi-Fi until it has a cable; SSID and key live only in the secret.
        age.secrets.vela-wifi.file = ../../../../secrets/vela-wifi.age;
        networking.networkmanager.ensureProfiles = {
          environmentFiles = [ config.age.secrets.vela-wifi.path ];
          profiles.home-wifi = {
            connection = {
              id = "home-wifi";
              type = "wifi";
              autoconnect = true;
            };
            wifi = {
              mode = "infrastructure";
              ssid = "$HOME_WIFI_SSID";
            };
            wifi-security = {
              key-mgmt = "wpa-psk";
              psk = "$HOME_WIFI_PSK";
            };
            ipv4.method = "auto";
            ipv6.method = "auto";
          };
        };
      };
  };
}
