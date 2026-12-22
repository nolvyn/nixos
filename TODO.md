# Pending Work

Only pending work and deferred decisions belong here. Entries do not authorize
implementation or deployment automatically.

## Recovery and deployment qualification

- Verify rescue media, private LUKS unlock access, previous-generation boot and
  journal-aware recovery/handoff procedures.
- Qualify installer SSH/age bootstrap, full pre-/post-kexec installation, first
  login and fingerprint/erase confirmations in a disposable VM.
- Validate SDDM through three physical cold boots with the actual displays;
  check intended-session input for two minutes and logout/login on each.
- Establish weekly storage-report history and verify the once-per-report Fish
  notification. Check printer queues and GitHub CLI/keyring state survive rollback.
- Perform a physical print and check Quickshell in a fresh session.
- Take Vela's OpenMausBot server over from the app's user unit
  (`docs/openmausbot-server.md`), then check desktop pairing and an Opus 5.6 turn.

## Optional confinement

- Decide separately on Celluloid confinement and physical playback,
  GPU/audio/portal qualification; keep the candidate disabled meanwhile.
- Decide separately on qBittorrent enforcement: verify profile loading/process
  label after closing/reopening, real transfers, TLS and VPN behavior. Preserve
  state, `~/torrents` scope and disabled Search.
- Decide whether to resume LocalSend sender/discovery tests, Anki WebEngine
  compatibility without weakening its native sandbox, and ONLYOFFICE attachment
  redesign. Assess further applications individually; no bulk permissive profiles.
- Defer CUPS attachment until its actual driver/filter chain and queues qualify.

## Deferred choices

- Drop the service-only `llm-agents-openmausbot` input once the shared
  `llm-agents` pin has Claude Code 2.1.354 or newer.
- Cross-host folder synchronization: choose folders/tool and index persistence;
  separate identity from rebuildable indexes and encrypt any recovery credentials.
- Pin mutable `npx`, `uvx`, OpenCode plugins and the `.mcp.json` GitHub invocation
  with an update process; retain the installer exemption.
- Gather several weekly persistence reports before choosing cleanup policy.
  Preserve precious state and bulk data; reject incomplete/missing-mount or
  implausible mass-orphan scans, exclude symlinks/protected paths, and consider
  quarantine/restore before deletion. Storage separation is a separate migration.

## Astraeus follow-up

- Run native Darwin builds and real-user/hardware checks; evaluation is insufficient.
- Retire the mac-app-util Tahoe pin/SBCL wrapper and MAS guards only after matching
  upstream fixes work on the Mac; retain the OmniWM pin.
- Decide whether to pin Homebrew taps/casks and Web Store payloads.
- Inspect old OmniWM `ipc.sock`/`ipc.sock.secret` cache files only when cleanup is
  requested; preserve the live Application Support socket.
- Review optional browser App Data access without granting it merely to inspect
  protected profile directories.

## Headless worker fleet follow-up

- Capture `nixos-generate-config` / `nixos-facter` hardware discovery on
  Mercury (`modules/aspects/hosts/mercury/hardware.nix`), add operator SSH
  authorized keys, rekey `secrets/*.age` for `Mercury`, and validate boot,
  clamshell lid-closed operation, and `charge_control_end_threshold` behavior.
- Measure Mercury's build memory and thermal behavior under real
  light/medium/heavy jobs before raising `nix.maxJobs`, `nix.cores`, or
  `worker.*` concurrency limits.
- Onboard further workers (and a `darwinServer` Mac) once hardware discovery
  and storage choices are confirmed.
- Qualify LUKS2 + TPM2 (`systemd-cryptenroll` PCR 7) unattended reboot recovery
  on headless laptops if encrypted-at-rest root is selected.
- Set up a dedicated always-on Nix binary cache (`extra-substituters` in
  `cache.nix`) and benchmark whether `sccache` improves Rust incremental rebuilds
  over local NVMe before enabling it.
- Vela: install headless (onboarding doc), rekey secrets for its host key,
  close LAN SSH once Tailscale works, then measure and raise its limits.
- Remove `ai.paseo` from worker hosts once native fleet execution replaces it.
