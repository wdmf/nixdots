{ monitors, ... }:

{
    wayland.windowManager.hyprland.settings.workspace_rule = [
        { workspace = "1"; persistent = true; monitor = monitors.main; default = true; }
        { workspace = "2"; persistent = true; monitor = monitors.main; }
        { workspace = "3"; persistent = true; monitor = monitors.main; }

        { workspace = "steam"; persistent = true; monitor = monitors.main; }
        { workspace = "esde"; persistent = true; monitor = monitors.main; }

        { workspace = "special:games"; persistent = false; monitor = monitors.main; }
        { workspace = "special:discord"; persistent = false; monitor = monitors.right; }
    ];
}
