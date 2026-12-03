let
  weebmachine = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPHKVO6qKd5sQXRMJ687TDt+eqKLt2cOE3LxzrjHnBSu";
  moenote = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAQk3xWsx4WS0WSrkEkRBfAgN+ZjDy3eHTFHNavS3JYu";
  vela = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICCDYx0BbhJK39CWEN8aBueb0M5pwwGkaCjW2ZWYwcyD";
  allHosts = [weebmachine moenote vela];
in
{
  "weeb-password.age".publicKeys = allHosts;
  "root-password.age".publicKeys = allHosts;
  "vela-wifi.age".publicKeys = [ weebmachine vela ];

  "syncthing-weebmachine-key.age".publicKeys = [ weebmachine ];
  "syncthing-weebmachine-cert.age".publicKeys = [ weebmachine ];
  "syncthing-moenote-key.age".publicKeys = [ moenote ];
  "syncthing-moenote-cert.age".publicKeys = [ moenote ];
}
