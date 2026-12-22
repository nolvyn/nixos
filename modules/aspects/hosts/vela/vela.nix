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
      ai.openmausbotServer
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

        # FITRIM can stall the NVMe for minutes and cannot be interrupted.
        # Keep the three-hour timer, but allow trim only in a quiet window.
        services.fstrim.interval = "*-*-* 00/3:15:00";
        systemd.services.fstrim.serviceConfig.ExecCondition = pkgs.writeShellScript "vela-trim-low-pressure" ''
          stats=/sys/block/nvme0n1/stat
          [ -r "$stats" ] || exit 1
          busy_ms() { ${pkgs.gawk}/bin/awk 'NF >= 10 { print $10; found=1 } END { exit !found }' "$stats"; }
          before=$(busy_ms) || exit 1
          ${pkgs.coreutils}/bin/sleep 5
          after=$(busy_ms) || exit 1
          [ "$after" -ge "$before" ] && [ "$((after - before))" -lt 3500 ] || {
            echo "Skipping trim: NVMe busy at least 70% over 5 seconds"
            exit 1
          }
          ${pkgs.gawk}/bin/awk '
            $1 == "full" {
              split($2, short, "=")
              split($3, medium, "=")
              quiet=(short[2]+0 < 3 && medium[2]+0 < 5)
            }
            END { exit !quiet }
          ' /proc/pressure/io || {
            echo "Skipping trim: full I/O pressure exceeds the trim thresholds"
            exit 1
          }
        '';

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
