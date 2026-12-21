{ lib, config, ... }:

{
    options.hyprland.mainMonitor = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Logical primary display";
    };
    # Sets monitor for focus on startup as user-defined primary
    config.wayland.windowManager.hyprland.settings.config.cursor =
        lib.optionalAttrs (config.hyprland.mainMonitor != null) {
            default_monitor = config.hyprland.mainMonitor;
        };
}
