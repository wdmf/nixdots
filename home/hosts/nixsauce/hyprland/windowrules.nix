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
        {
            name = "steam";
            match.class = "^steam$";
            workspace = "steam silent";
            float = true;
            tag = "+nomove";
        }
        {
            name = "steamTile";
            match.class = "^steam$";
            match.title = "^Steam$";
            scrolling_width = 1.0; # Maximized by default, regardless of neighbors
            tile = true;
        }
    ];
}
