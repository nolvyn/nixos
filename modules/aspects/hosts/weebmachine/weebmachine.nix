{ den, ... }:
let
  # The preparation script records the GPT partition UUID after provisioning.
  projectsPartUUID = "c4f2ae6f-73ea-4ca3-ba43-73e42d076498";
  projectsPath = "/home/weeb/projects";
  projectsMarker = "${projectsPath}/.projects-on-samsung";
in
{
  den.hosts.x86_64-linux.WeebMachine = {
    persistence.enable = true;
    paseo.blorfBridge.enable = true;
    users.weeb = { };
  };

  den.aspects.WeebMachine = {
    includes = with den.aspects; [
      ai.openbot
      nixosBase
      nixosStorage
      nixosSecurity
      linuxDesktop
      workstation
    ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      lib.mkMerge [
        {
          hardware.bluetooth.powerOnBoot = lib.mkForce true;
          services.fstrim = {
            enable = true;
            interval = "Mon *-*-* 05:00:00";
          };
          systemd.timers.fstrim.timerConfig = {
            Persistent = true;
            AccuracySec = "1min";
            RandomizedDelaySec = "0";
          };
        }
        (lib.mkIf (projectsPartUUID == null) {
          environment.persistence."/persistent".users.weeb.directories = [ "projects" ];
        })
        (lib.mkIf (projectsPartUUID != null) {
          # Stage 2 can read the key after the encrypted persistent filesystem mounts.
          environment.etc.crypttab.text = ''
            projects /dev/disk/by-partuuid/${projectsPartUUID} /persistent/projects-ssd/unlock.key luks,nofail,headless=yes,discard,x-systemd.device-timeout=10s
          '';
          environment.etc."projects-ssd-guard".source = pkgs.writeShellScript "projects-ssd-guard" ''
            mapper=/dev/mapper/projects
            if [[ -b "$mapper" && -f "${projectsMarker}" && ! -L "${projectsMarker}" ]]; then
              device=$(${pkgs.util-linux}/bin/lsblk -dnro MAJ:MIN "$mapper")
              mounted=$(${pkgs.util-linux}/bin/findmnt -rn -M "${projectsPath}" -o FSTYPE,MAJ:MIN)
              if [[ -n "$device" && "$mounted" == "ext4 $device" ]]; then
                exit 0
              fi
            fi
            printf '%s\n' 'Job refused: the Samsung projects SSD is not mounted at ${projectsPath} or .projects-on-samsung is missing.' >&2
            exit 78
          '';

          systemd.services.paseo.unitConfig = {
            RequiresMountsFor = [ projectsPath ];
            ConditionPathIsMountPoint = projectsPath;
            ConditionPathExists = projectsMarker;
          };

          # User units cannot pull mounts from the system manager. Check the
          # mount at activation and order the owner's user manager after it.
          systemd.user.services.blorf-personal-start.unitConfig.ConditionPathIsMountPoint =
            projectsPath;
          systemd.user.units = lib.genAttrs [
            "blorf-server.service"
            "blorf-supervisor.service"
            "blorf-android-main-smoke.service"
            "blorf-android-main-smoke.timer"
            "blorf-paseo-bridge@.service"
            "disk-cleanup.service"
            "disk-cleanup.timer"
            "gaming-auto.service"
            "land-queue.service"
            "main-red-revert.service"
            "main-red-revert.timer"
            "paseo-blorf-bridge.service"
            "personal-auto-upgrade.service"
            "revived-lane-guard.service"
            "revived-lane-guard.timer"
            "standing-check.service"
            "standing-check.timer"
          ] (_: {
            overrideStrategy = "asDropin";
            text = ''
              [Unit]
              ConditionPathIsMountPoint=${projectsPath}
              ConditionPathExists=${projectsMarker}
            '';
          });

          fileSystems.${projectsPath} = {
            device = "/dev/mapper/projects";
            fsType = "ext4";
            options = [
              "noatime"
              "nofail"
              "x-systemd.device-timeout=15s"
              "x-systemd.requires=systemd-cryptsetup@projects.service"
              "x-systemd.before=user@${toString (if config.users.users.weeb.uid == null then 1000 else config.users.users.weeb.uid)}.service"
            ];
          };
        })
      ];
  };
}
