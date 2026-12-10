{ inputs, ... }:

{
    imports = [ inputs.umbriel.homeModules.default ];

    programs.umbriel = {
        enable = true;
        settings = {
            keybinds = {
                "Mod+Return" = "spawn alacritty";
                "Mod+Shift+C" = "window-close";
                "Mod+B" = "spawn firefox";
                "Mod+H" = "window-focus-left";
                "Mod+L" = "window-focus-right";
                "Mod+O" = "overview-toggle";
            };
            input.keyboard = {
                layout = "us";
                numlock_toggle = true;
                repeat_rate = 30;
                repeat_delay = 300;
            };
            input.focus = {
                follows_mouse = "off";
            };
            input.touchpad = {
                natural_scroll = true;
                accel_profile = "adaptive";
                scroll_factor = 0.40;
                sensitivity = -0.05;
                scroll_method = "two_finger";
            };
            output.eDP-1 = {
                scale = 1.75;
            };
            input.cursor = {
                size = 28;
            };
        };
    };
}
