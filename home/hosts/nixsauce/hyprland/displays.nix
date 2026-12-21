{ ... }:
{
    wayland.windowManager.hyprland.settings = {
        monitor = [
            {
                output = "DP-1";
                mode = "2560x1440@165.08";
                position = "0x630"; # logical primary
            }
            {
                output = "HDMI-A-1";
                mode = "2560x1440@74.97";
                position = "2560x0";
                transform = 1; # rotate 90 clockwise
            }
        ];
    };
}
