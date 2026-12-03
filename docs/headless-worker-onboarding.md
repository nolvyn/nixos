# Headless worker onboarding

Setup for headless NixOS worker hosts (Mercury first). Each worker runs on its
own and joins over Tailscale + SSH. Workers do not use WeebMachine's
Disko/rollback/impermanence layout.

## 1. Disk

- GPT, 1 GiB ESP at `/boot`, rest `ext4` at `/`, zram swap only.
- Laptops: LUKS2 with TPM2 auto-unlock (`systemd-cryptenroll --tpm2-pcrs=7`
  after Secure Boot is on) plus an offline recovery passphrase. Not
  initrd-SSH unlock, which blocks unattended reboots.

## 2. Install

1. Boot the NixOS minimal ISO in UEFI mode (SVM on if KVM is wanted).
2. Partition and format the verified target disk (`lsblk` first; destructive).
3. `nixos-generate-config --root /mnt --show-hardware-config` and copy the
   result into `modules/aspects/hosts/<host>/hardware.nix`. Remove every
   `PLACEHOLDER`.
4. Generate the host key (`ssh-keygen -t ed25519 -N "" -f
   /mnt/etc/ssh/ssh_host_ed25519_key`), add its public key to
   `secrets/secrets.nix`, then `agenix -r` on the workstation.
5. Add your operator public key to `ssh.authorizedKeys` in `<host>.nix`.
6. `nixos-install --no-root-passwd --flake /mnt/home/weeb/nixos#<host>`, then
   reboot. Later updates: `nh os switch . -H <host>`.

### No screen (Vela)

1. Build `installer/iso.nix` (command in the file) and write it to a USB stick.
2. On the target: Ethernet + USB stick, power on. An empty disk boots the
   stick by itself; a disk that already has an OS needs the boot menu once
   (screen + keyboard).
3. Generate the host key locally, add its public key to `secrets/secrets.nix`
   and run `agenix -r`.
4. From the workstation: `nix run github:nix-community/nixos-anywhere --
   --flake .#Vela --generate-hardware-config nixos-generate-config
   modules/aspects/hosts/vela/hardware-configuration.nix --extra-files <dir
   with etc/ssh/ssh_host_ed25519_key> root@vela-install.local`.

## 3. Join

1. `sudo tailscale up`, then from the workstation: `ssh weeb@<host> hostname`.
   If LAN SSH was opened for bootstrap, close it again (`ssh.openFirewall = false`).
2. Sign in to the CLIs on the worker with device-code flows (`gh auth login`,
   `codex login`, …). Credentials stay on that host.
3. Paseo listens on `127.0.0.1:6767` only, with no relay. Enroll from the
   coordinator: `paseo host add 'ssh://weeb@<host>' --label <host>`.
4. Limits and capabilities are published in `/etc/worker-limits.json` and
   `/etc/worker-capabilities.d/`.

## 4. Check

```sh
loginctl show-user weeb -p Linger
systemctl status paseo earlyoom --no-pager
cat /etc/worker-limits.json; zramctl
cat /sys/class/power_supply/BAT0/charge_control_end_threshold  # laptops
```

Close the lid for 30 s while connected over SSH. The host must stay up.

Sources live on local disk under `~/projects` and sync through git. No
NFS, SSHFS or Syncthing.
