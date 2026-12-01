{ den, ... }:
{
  den.hosts.x86_64-linux.WeebMachine = {
    persistence.enable = true;
    paseo.blorfBridge.enable = true;
    users.weeb = { };
  };

  den.aspects.WeebMachine = {
    includes = with den.aspects; [
      nixosBase
      nixosStorage
      nixosSecurity
      linuxDesktop
      workstation
    ];

    nixos =
      { lib, ... }:
      {
        hardware.bluetooth.powerOnBoot = lib.mkForce true;
      };
  };
}
