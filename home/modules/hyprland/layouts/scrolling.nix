{ lib, ... }:

{
    wayland.windowManager.hyprland.settings = {
        config.scrolling = {
            column_width = 0.5;
            direction = "right";
            wrap_focus = false;
            wrap_swapcol = false;
        };
    };
}
