{ ... }:
let
    monitors = {
        main = "DP-1";
        right = "HDMI-A-1";
    };
in
{
    _module.args = { inherit monitors; };
    hyprland.mainMonitor = monitors.main;
    wayland.windowManager.hyprland.settings = {
        monitor = [
            {
                output = monitors.main;
                mode = "2560x1440@165.08";
                position = "0x630"; # logical primary
            }
            {
                output = monitors.right;
                mode = "2560x1440@74.97";
                position = "2560x0";
                transform = 1; # rotate 90 clockwise
            }
        ];
    };
}
