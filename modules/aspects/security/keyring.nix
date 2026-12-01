{ ... }:
{
  den.aspects.security.provides.keyring = {
    nixos =
      { host, lib, ... }:
      lib.mkMerge [
        {
          services.gnome.gnome-keyring.enable = true;
          programs.seahorse.enable = true; # GUI Keyring Manager
        }
        (lib.optionalAttrs host.persistence.enable {
          environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
            ".local/share/keyrings"
          ];
        })
      ];
  };
}
