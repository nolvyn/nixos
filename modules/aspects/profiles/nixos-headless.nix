{ den, ... }:
{
  # Headless NixOS server baseline: hardened OS, SSH, Tailscale, journald, zram, and admin CLI tools,
  # without a display manager, window manager, GUI/Electron apps, audio, bluetooth, printing, or gaming.
  den.aspects.nixosHeadless = {
    includes = with den.aspects; [
      base
      fish
      nixosBase
      nixosSecurity
    ];

    nixos =
      { host, pkgs, ... }:
      {
        users.users.${host.userName}.linger = true;

        services.journald.settings.Journal.SystemMaxUse = "2G";

        environment.systemPackages = with pkgs; [
          btop
          curl
          dnsutils
          ethtool
          fd
          file
          jq
          lsof
          ncdu
          pciutils
          psmisc
          ripgrep
          rsync
          smartmontools
          strace
          tcpdump
          tmux
          tree
          unzip
          usbutils
          wget
        ];
      };
  };
}
