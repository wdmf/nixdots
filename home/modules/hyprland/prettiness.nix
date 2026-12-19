{ ... }:

{
    wayland.windowManager.hyprland.settings = {
        config = {
            general = {
                gaps_in = 5;
                gaps_out = 10;
                border_size = 2;
            };

            decoration = {
                rounding = 0;
            };
        };
        animation = [
            {
                leaf = "workspaces";
                enabled = true;
                speed = 8;
                bezier = "default";
                style = "slidevert";
            }
        ];
    };
}
