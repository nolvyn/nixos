{ ... }:
{
  # OpenMausBot (MausBot) desktop app, repackaged from the official x86_64 Ubuntu .deb.
  den.aspects.ai.provides.openmausbot = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
          {
            # Electron browser data, window state and the keyring-sealed credentials.bin.
            directory = ".config/openmausbot";
            mode = "0700";
          }
          {
            # Transcripts, keys and events.
            directory = ".openmausbot";
            mode = "0700";
          }
        ];
      };

    homeManager =
      { lib, pkgs, ... }:
      let
        openmausbot = pkgs.stdenv.mkDerivation (finalAttrs: {
          pname = "openmausbot";
          # Shared with the headless server (./openmausbot-server.nix).
          inherit (import ./_openmausbot/release.nix) version;

          # Matches the release digest, SHA256SUMS-ubuntu-x64.txt and latest-linux.yml.
          src = pkgs.fetchurl {
            url = "https://github.com/milind-soni/OpenMausBot/releases/download/v${finalAttrs.version}/OpenMausBot-${finalAttrs.version}-amd64.deb";
            hash = "sha256-sxSXjZsiSuggSIM2Ub5Bwk58j6O6yILQRJ1yvTLOdPc=";
          };

          __structuredAttrs = true;
          strictDeps = true;

          nativeBuildInputs = with pkgs; [
            autoPatchelfHook
            dpkg
            librsvg
            makeWrapper
            wrapGAppsHook3
          ];

          # Linked by Electron, the bundled bot browser and the native Node modules.
          buildInputs = with pkgs; [
            alsa-lib
            at-spi2-atk
            at-spi2-core
            cairo
            cups
            dbus
            expat
            gdk-pixbuf
            glib
            gtk3
            gtk4
            libdrm
            libgbm
            libx11
            libxcb
            libxcomposite
            libxdamage
            libxext
            libxfixes
            libxkbcommon
            libxrandr
            nspr
            nss
            pango
            (lib.getLib stdenv.cc.cc)
            systemdLibs
          ];

          # Loaded with dlopen, as in nixpkgs' Electron library path.
          runtimeDependencies = map lib.getLib (
            with pkgs;
            [
              gtk4
              libGL
              libnotify
              libpulseaudio
              libsecret
              libxkbfile
              libxshmfence
              pciutils
              pipewire
              speechd-minimal
              vulkan-loader
            ]
          );

          dontConfigure = true;
          dontBuild = true;
          # Prebuilt Electron: stripping and RPATH shrinking only damage it.
          dontStrip = true;
          dontPatchELF = true;
          # Keep upstream scripts byte-identical; NixOS provides /bin/sh and /usr/bin/env.
          dontPatchShebangs = true;
          dontWrapGApps = true;
          dontAutoPatchelf = true;

          installPhase = ''
            runHook preInstall

            app="$out/opt/OpenMausBot"
            mkdir -p "$out/opt"
            cp -r opt/OpenMausBot "$app"
            # Nix pins the version. Without app-update.yml the app never checks, downloads or installs updates.
            rm "$app/resources/app-update.yml"
            ln -sf ${lib.getLib pkgs.vulkan-loader}/lib/libvulkan.so.1 "$app/libvulkan.so.1"

            install -Dm644 -t "$out/share/applications" usr/share/applications/com.openmausbot.app.desktop
            substituteInPlace "$out/share/applications/com.openmausbot.app.desktop" \
              --replace-fail "Exec=/opt/OpenMausBot/openmausbot %U" "Exec=openmausbot %U"

            icon=usr/share/icons/hicolor/scalable/apps/openmausbot.svg
            install -Dm644 -t "$out/share/icons/hicolor/scalable/apps" "$icon"
            for size in 16 24 32 48 64 128 256 512; do
              mkdir -p "$out/share/icons/hicolor/''${size}x''${size}/apps"
              rsvg-convert -w "$size" -h "$size" -o "$out/share/icons/hicolor/''${size}x''${size}/apps/openmausbot.png" "$icon"
            done

            runHook postInstall
          '';

          postFixup = ''
            app="$out/opt/OpenMausBot"
            # The app refuses Cua Driver binaries that differ from their pinned SHA-256, so they stay unpatched
            # (nix-ld can run them). Local control is off on Wayland anyway.
            autoPatchelf -- $(find "$app" -mindepth 1 -maxdepth 1 -type f) \
              $(find "$app/resources" -mindepth 1 -maxdepth 1 ! -name cua-linux-x64)
            # Electron 43's ANGLE loads the system GL and Vulkan drivers, as patched in nixpkgs' electron.
            patchelf --add-rpath ${
              lib.makeLibraryPath (
                with pkgs;
                [
                  libGL
                  pciutils
                  vulkan-loader
                ]
              )
            } "$app/libEGL.so" "$app/libGLESv2.so"

            # No sandbox flags: the store cannot hold a setuid chrome-sandbox, so Chromium uses user namespaces.
            # wrapGAppsHook3's binary makeWrapper cannot expand the Wayland flags at run time (nixpkgs#172583).
            # Chromium does not recognise Hyprland and would pick its basic_text store, which the app treats as no
            # encryption (plain MCP sign-in file, no organization sign-in). Use the desktop profile's GNOME Keyring.
            makeShellWrapper "$app/openmausbot" "$out/bin/openmausbot" \
              "''${gappsWrapperArgs[@]}" \
              --suffix PATH : ${lib.makeBinPath [ pkgs.xdg-utils ]} \
              --add-flags "--password-store=gnome-libsecret" \
              --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
          '';

          meta = {
            description = "Local-first chat app for running a team of AI agents";
            homepage = "https://github.com/milind-soni/OpenMausBot";
            changelog = "https://github.com/milind-soni/OpenMausBot/releases/tag/v${finalAttrs.version}";
            # Apache-2.0 app; the bundle includes proprietary SDKs (Claude Agent SDK, Cursor SDK).
            license = with lib.licenses; [
              asl20
              unfree
            ];
            sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
            mainProgram = "openmausbot";
            platforms = [ "x86_64-linux" ];
          };
        });
      in
      lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && pkgs.stdenv.hostPlatform.isx86_64) {
        home.packages = [ openmausbot ];
      };
  };
}
