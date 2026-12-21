{ lib, ... }:
{
  den.aspects.hyprland = {
    nixos = { host, pkgs, ... }: {
      environment.persistence."/persistent".users.${host.userName}.directories = [
        ".config/hypr"
      ];

      programs.hyprland = {
        enable = true;
        withUWSM = false;
        xwayland.enable = true;
        # Fix upstream Hyprland 0.57.2 null-deref SIGSEGV in
        # CFullscreenController::setFullscreenMode when XWayland windows
        # (e.g. Steam/Proton games and launchers) map or unmap without an
        # assigned workspace fullscreen handler. Remove once upstream fixes it.
        package = pkgs.hyprland.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.writeText "hyprland-0.57.2-null-fs-handler.patch" ''
              --- a/src/managers/fullscreen/FullscreenController.cpp
              +++ b/src/managers/fullscreen/FullscreenController.cpp
              @@ -316,6 +316,10 @@
                   const bool WAS_LAYOUT_HANDLED = layoutManagedFS(window);
               
                   const auto ORIGINAL_FS_HANDLER = getFsHandler(window, WAS_LAYOUT_HANDLED);
              +    if (!ORIGINAL_FS_HANDLER) {
              +        LOG(Log::ERR, "window {} doesn't have FS handler assinged. This should never happen", window->metadata().title());
              +        return;
              +    }
                   const auto OLD_FS_MODES        = ORIGINAL_FS_HANDLER->getFullscreenModes(window->windowTarget());
               
                   const auto TO_BE_USED_FS_HANDLER = getFsHandler(window, layoutAware.value_or(WAS_LAYOUT_HANDLED));
            '')
          ];
        });
      };

      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      environment.systemPackages = with pkgs; [
        hyprlock
        hyprpaper
        hyprshot
        hyprsunset
      ];
    };

    homeManager =
      {
        host,
        config,
        pkgs,
        ...
      }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        home.file = {
          ".config/hypr/hyprland.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/hyprland.lua";
          ".config/hypr/hyprpaper.conf".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/hyprpaper.conf";
          ".config/hypr/hyprlock.conf".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/hyprlock.conf";
          ".config/hypr/modules/animations.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/animations.lua";
          ".config/hypr/modules/autostart.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/autostart.lua";
          ".config/hypr/modules/constants.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/constants.lua";
          ".config/hypr/modules/decorations.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/decorations.lua";
          ".config/hypr/modules/input.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/input.lua";
          ".config/hypr/modules/keybinds.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/keybinds.lua";
          ".config/hypr/modules/monitors.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/monitors.lua";
          ".config/hypr/modules/workspaces.lua".source =
            config.lib.file.mkOutOfStoreSymlink "${host.flakeDir}/config/hypr/modules/workspaces.lua";
        };
      };
  };
}
