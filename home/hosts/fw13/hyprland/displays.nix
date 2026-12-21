{ ... }:
let
    monitors = {
        main = "eDP-1";
    };
in
{
    _module.args = { inherit monitors; };
    displays.primary = monitors.main;

    wayland.windowManager.hyprland.settings = {
        monitor = [
            {
                output = monitors.main;
                mode = "2880x1920@120.00";
                position = "0x0"; # logical primary
            }
        ];
    };
}
