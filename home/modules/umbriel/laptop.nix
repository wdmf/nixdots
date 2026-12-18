{ ... }:
{
    programs.umbriel.settings = {
        keybinds = {
            "XF86MonBrightnessUp" = "spawn brightnessctl set 10%+";
            "XF86MonBrightnessDown" = "spawn brightnessctl set 10%-";
        };
    };
}
