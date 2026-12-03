# Headless installer USB: boots, gets DHCP on Ethernet, announces itself as
# vela-install.local and accepts SSH as root with the operator key only.
# Build (repo root): nix build --impure -o /tmp/vela-iso --expr 'import ./installer/iso.nix { nixpkgs = (builtins.getFlake (toString ./.)).inputs.nixpkgs; wifi = { ssid = "..."; pskFile = /path/to/psk; }; }'
{ nixpkgs, wifi ? null }:
(import "${nixpkgs}/nixos/lib/eval-config.nix" {
  system = "x86_64-linux";
  modules = [
    "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
    {
      networking.hostName = "vela-install";
      services.openssh.enable = true;
      services.openssh.settings.PasswordAuthentication = false;
      users.users.root.openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJyvLVR7jxAwGTVExXQvBcVz3AzXK+qyEd5fO/BX9TGN" ];
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        publish = {
          enable = true;
          addresses = true;
        };
      };
      # wifi = { ssid = "..."; pskFile = /private/path; } (kept out of the repo).
      networking.networkmanager.ensureProfiles.profiles = nixpkgs.lib.optionalAttrs (wifi != null) {
        home-wifi = {
          connection = {
            id = "home-wifi";
            type = "wifi";
          };
          wifi.ssid = wifi.ssid;
          wifi-security = {
            key-mgmt = "wpa-psk";
            psk = builtins.readFile wifi.pskFile;
          };
        };
      };
      isoImage.squashfsCompression = "zstd -Xcompression-level 6";
    }
  ];
}).config.system.build.isoImage
