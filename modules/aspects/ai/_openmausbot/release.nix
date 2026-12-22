# The upstream OpenMausBot release shared by the desktop app (../openmausbot.nix) and the headless server
# (./server.nix): pairing needs both on one version, so bump them together and deploy servers first.
{
  version = "0.1.213";
  # NODE_PIN.version in this release's desktop electron/server-install-plan.mjs. "Your own server" pairing looks
  # for node/<this>/bin/node in the install folder; see ../openmausbot-server.nix.
  desktopSshNode = "24.22.0";
}
