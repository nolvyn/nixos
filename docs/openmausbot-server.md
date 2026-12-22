# OpenMausBot server

`ai.openmausbotServer` (`modules/aspects/ai/openmausbot-server.nix`) runs the
official npm `openmausbot` headless server (`openmausbot serve`) as a system
service for one user, on loopback only, without GUI parts. It is opt-in: only
Vela includes it, no profile does. The desktop app (`ai.openmausbot`) and the
server share the release in `modules/aspects/ai/_openmausbot/release.nix`.

## Another host

1. Add `ai.openmausbotServer` to the host aspect's `includes`.
2. The user needs a Home Manager profile with `muse` and `opencode` (`ai.cli`);
   the build fails without them. The agent SDK's bundled executables need
   `programs.nix-ld` (on in `devWorker`). The user must linger
   (`nixosHeadless`): the service runs in `user-<uid>.slice`, which logind stops
   at logout otherwise. Without a declared uid, the slice is
   `host.worker.userSliceUid`'s and the start check refuses another uid.
3. Set `openmausbotServer` host values only where the defaults below differ.
4. Sign the CLIs in once as that user, interactively. Sign-ins stay in home.

| Option | Default | Purpose |
| --- | --- | --- |
| `user` | `host.userName` | Account the server and bots run as |
| `dataDir` | `/home/<user>/.openmausbot-server/data` | Server state; its folder is the install folder |
| `label` | `host.hostName` | Name shown in the app |
| `port` | `8799` | Loopback HTTP port |
| `webhookPort` | `port + 1` | Loopback webhook port |
| `desktopLayout` | `true` | Keep the desktop pairing layout (below) |
| `providerCommands` | `muse`, `opencode` | CLIs taken from the Home Manager profile |
| `writablePaths` | `/home/<user>` | Writable beside the install folder |

## Service

`openmausbot serve --local --no-pair --label <label> --port <port> --data-dir
<dataDir>`, `Restart=always` like upstream's own unit (exit 78 waits for a
person). `--local` ignores remote access saved in the data dir.

PATH, in order:

1. Claude Code from the `llm-agents-openmausbot` input, for this service only
   (Opus 5.6 needs 2.1.354 or newer); nothing else uses that input.
2. `/etc/openmausbot-server/bin`: links to `providerCommands` in the user's
   profile, so CLI updates reach new turns without a server restart.
3. `<user>/.nix-profile/bin`, `/run/current-system/sw/bin`, `/run/wrappers/bin`,
   as the old user unit had. Setuid wrappers do not work (`NoNewPrivileges`).

OpenMausBot itself puts `<dataDir>/tools/npm/bin` first for CLIs installed from
the app; avoid those on Nix hosts.

Environment: `DO_NOT_TRACK=1`, `OMB_TELEMETRY=0` and `OMB_DAILY_CHECKIN=0` turn
usage reporting off. `ANTHROPIC_CUSTOM_MODEL_OPTION=claude-opus-5-6` with the
name `Opus 5.6` adds the model to the Claude list; a value in Claude Code's own
settings `env` would override the service's. `OMB_CLAUDE_AUTOCOMPACT=auto` passes
`--autocompact auto` to OpenMausBot's Claude Code runs: Claude Code picks the
window for the model (without it, OpenMausBot uses 200k for this model).

Memory: the service runs in the user's slice, as the app's user unit did, so
the slice's existing cap (`host.worker.userSliceMemory*`) covers the user, the
server and its bots together.

Hardening: `UMask=0077`, `ProtectSystem=strict` with the install folder and
`writablePaths` writable, private `/tmp` (cleared on restart), no setuid, kernel
and cgroup protection. Device, namespace and syscall limits stay off: bots run bwrap,
Chrome and KVM tools.

One listener: `ExecCondition` skips the unit (skipped is not failed, and is not
restarted) while the app's user unit `openmausbot-server.service` is enabled or
either port is already listening, and when the user's uid is not the slice's.
The data dir lease also refuses a second server on the same data.

## Desktop pairing layout

The desktop app's "Your own server" reads the install folder over SSH. Before
each start, an unprivileged step keeps there:

- `app/<version>/` as a real folder whose `node_modules` links to the package;
- `current -> app/<version>` and the `port` file;
- `node/<desktopSshNode>/bin/` with Node.js plus `cat cut grep ln mkdir mv rm
  tail tr`, which the app's install script runs after resetting PATH (NixOS has
  none of them there).

It only adds or refreshes links (missing ones, other store links and links to
`/run/current-system/sw/bin/<same name>`) and the port file and removes folders it made
for older versions. An npm install, a real `current` or a foreign file stays,
with a warning in the journal; a problem never keeps the server down. The app
then finds the server installed and running and only pairs. With no `npm` in
`node/<pin>/bin`, a newer app keeps the version there instead of installing a
second server. Keep the app and server on one release: an app with a new Node
pin installs and enables its own user unit, which fails on the taken port and
takes over at the next boot. Never press Uninstall for this host in the app: it
removes the layout and, if asked, the data dir under the running server.

## Takeover from the app's user unit

Once, as the owner, after deploying a generation with the aspect. The system
unit is skipped until step 2. No home-level override is left behind: the start
check and the taken port keep it to one listener.

1. `systemctl status openmausbot-server --no-pager` shows the condition skip.
2. `systemctl --user disable --now openmausbot-server.service`
3. Move the app's unit file out of the unit path: `mkdir -p
   ~/.openmausbot-server/backup && mv
   ~/.config/systemd/user/openmausbot-server.service
   ~/.openmausbot-server/backup/ && systemctl --user daemon-reload`
4. `sudo systemctl start openmausbot-server.service`
5. Check: `curl -fsS http://127.0.0.1:8799/api/health` (app `openmausbot`, the
   release version), `ss -ltn 'sport = :8799 or sport = :8800'` (127.0.0.1
   only), `journalctl -u openmausbot-server -b --no-pager`. The paired app
   entry keeps working: same port and data.

Back: `sudo systemctl stop openmausbot-server.service`, `mv
~/.openmausbot-server/backup/openmausbot-server.service ~/.config/systemd/user/
&& systemctl --user daemon-reload && systemctl --user enable --now
openmausbot-server.service`. The system unit then stays skipped.

## Bumping

1. Set `version` in `release.nix`, and `desktopSshNode` to `NODE_PIN.version` in
   the new app's `electron/server-install-plan.mjs`. Update the desktop `.deb`
   hash in `openmausbot.nix`.
2. Server: set `src.hash` to `npm view openmausbot@<version> dist.integrity`.
   In the unpacked npm tarball run `npm install --package-lock-only
   --ignore-scripts`, then cut the lockfile to x86_64 glibc Linux, optional
   edges included (`npm ci` rejects missing optional entries):

   ```sh
   jq 'def fits: ((.os // ["linux"]) | index("linux")) and ((.cpu // ["x64"]) | index("x64")) and ((.libc // ["glibc"]) | index("glibc"));
     (.packages | with_entries(select(.value | fits | not)) | keys | map(sub("^.*node_modules/"; ""))) as $dropped
     | .packages |= (with_entries(select(.value | fits))
         | map_values(if .optionalDependencies then .optionalDependencies |= with_entries(select(.key as $k | $dropped | index($k) | not)) else . end))' \
     package-lock.json > modules/aspects/ai/_openmausbot/package-lock.json
   ```

3. Set `npmDepsHash = lib.fakeHash`, build the unit
   (`nix build path:.#nixosConfigurations.Vela.config.systemd.units."openmausbot-server.service".unit`)
   and take the reported hash.
4. Deploy servers first, then desktops.

Claude Code for the service: change the revision in the aspect's
`llm-agents-openmausbot` input, `nix run .#write-flake`, then `nix flake update
llm-agents-openmausbot`.

## Not managed

The data dir contents, provider sign-ins, Claude Code settings, `<dataDir>/tools`,
the old npm install and Node.js under the install folder, and the app's user
unit file. None of it belongs in Git or the store.
