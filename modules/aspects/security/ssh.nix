{ ... }:
{
  den.aspects.security.provides.ssh = {
    nixos =
      { host, lib, ... }:
      lib.mkMerge [
        {
          services.openssh = {
            enable = true;
            openFirewall = host.ssh.openFirewall;
            hostKeys = [
              {
                path = "/etc/ssh/ssh_host_ed25519_key";
                type = "ed25519";
              }
            ];
            settings = {
              PermitRootLogin = "no"; # Must be set to "yes" on target machine for NixOS Anywhere install
              PasswordAuthentication = false;
              KbdInteractiveAuthentication = false;
            };
          };
        }
        (lib.optionalAttrs (host.ssh.authorizedKeys != [ ]) {
          users.users.${host.userName}.openssh.authorizedKeys.keys = host.ssh.authorizedKeys;
        })
        (lib.optionalAttrs host.ssh.allowTailscale {
          networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
        })
        (lib.optionalAttrs host.persistence.enable {
          environment.persistence.${host.persistence.path} = {
            files = [
              "/etc/ssh/ssh_host_ed25519_key"
              "/etc/ssh/ssh_host_ed25519_key.pub"
            ];
            users.${host.userName}.directories = [ ".ssh" ];
          };
        })
      ];
  };
}
