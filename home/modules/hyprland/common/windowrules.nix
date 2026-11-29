{ ... }:

{
    wayland.windowManager.hyprland.settings.window_rule = [
        # Fix window dragging issues with XWayland
        # From hyprland docs
        {
            name  = "fix-xwayland-drags";
            match = {
                class = "^$";
                title = "^$";
                xwayland = true;
                float = true;
                fullscreen = false;
                pin = false;
            };
            no_focus = true;
        }
    ];
}
