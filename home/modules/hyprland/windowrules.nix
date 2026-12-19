{ ... }:
# Generally, I should configure windowrules in host-specific configs,
# given that they are often tied in with workspaces, which are better
# done that way. Only apply TRULY universal windowrules here.

# Windows tagged with "+nomove" are prevented from being moved
# via keybinds as per the guardedMove function in  binds/helpers.nix
# i.e. tag = "+nomove"; under a windowrule definition.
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
