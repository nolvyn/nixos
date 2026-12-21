require("modules.animations")
require("modules.autostart")
require("modules.decorations")
require("modules.input")
require("modules.keybinds")
require("modules.monitors")
require("modules.workspaces")

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("GDK_SCALE", "2")

hl.config({
    ecosystem = {
        no_update_news = true,
    },
    -- Fix Blurry Electron Apps
    xwayland = {
        force_zero_scaling = true,
    },
    general = {
        gaps_in                 = 2,
        gaps_out                = 4,
        border_size             = 1,
        resize_on_border        = true,
        ["col.active_border"]   = { colors = { "rgba(cba6f7ff)", "rgba(89b4faff)" }, angle = 45 },
        ["col.inactive_border"] = "rgba(6c7086ff)",
        layout                  = "dwindle",
    },
    dwindle = {
        preserve_split = true,
    },
    -- TEMPORARY (Hyprland 0.57.2 CFullscreenController::setFullscreenMode crash on XWayland unmap):
    misc = {
        on_focus_under_fullscreen = 0,
    },
    -- Prevent Hyprland 0.57+ from auto-switching 10-bit HDR monitors into HDR
    -- mode when Wayland Chromium/Electron apps (Brave, Spotify, VS Code) go
    -- fullscreen, which caused a 2-3s black screen and washed-out gray colors.
    render = {
        cm_auto_hdr = 0,
    },
})
