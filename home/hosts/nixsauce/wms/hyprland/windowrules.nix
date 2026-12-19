{ ... }:

# Windows tagged with "+nomove" are prevented from being moved
# via keybinds as per the guardedMove function in  binds/helpers.nix
# i.e. tag = "+nomove"; under a windowrule definition.
{
    wayland.windowManager.hyprland.settings.window_rule = [
        {
            name = "discord";
            match.class = "^discord$";
            workspace = "special:discord silent";
            tag = "+nomove";
        }
    ];
}
