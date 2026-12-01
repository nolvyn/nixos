{ ... }:
{
  den.aspects.tailscale = {
    nixos =
      { host, lib, ... }:
      lib.mkMerge [
        {
          services.tailscale.enable = true;
        }
        (lib.optionalAttrs host.persistence.enable {
          environment.persistence.${host.persistence.path}.directories = [ "/var/lib/tailscale" ];
        })
      ];
  };
}
