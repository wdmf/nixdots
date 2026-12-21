{ monitors, ... }:

{
    wayland.windowManager.hyprland.settings.workspace_rule = [
        { workspace = "steam"; persistent = true; monitor = monitors.main; }
        { workspace = "esde"; persistent = true; monitor = monitors.main; }

        { workspace = "special:games"; persistent = false; monitor = monitors.main; }
        { workspace = "special:discord"; persistent = false; monitor = monitors.right; }
    ];
}
