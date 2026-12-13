{ username, pkgs, inputs, ... }:

{
    imports = [ inputs.umbriel.homeModules.default ];

    programs.umbriel = {
        enable = true;
        settings = {
            keybinds = {
                "Mod+Return" = {
                    action = "spawn alacritty";
                    repeat = false;
                };
                "Mod+Shift+Return" = {
                    action = "spawn umbriel msg column-focus-last; umbriel msg spawn alacritty";
                    repeat = false;
                };
                "Mod+Shift+C" = {
                    action = "window-close";
                    repeat = false;
                };
                "Mod+B" = {
                    action = "spawn firefox";
                    repeat = false;
                };
                "Mod+Shift+B" = {
                    action = "spawn umbriel msg column-focus-last; umbriel msg spawn firefox";
                    repeat = false;
                };
                "Mod+O" = {
                    action = "overview-toggle";
                    repeat = false;
                };
                "Mod+H" = "window-focus-left";
                "Mod+L" = "window-focus-right";
                "Mod+J" = "window-focus-or-workspace-down";
                "Mod+K" = "window-focus-or-workspace-up";
                "Mod+P" = "workspace-focus-last";
                "Mod+S" = "window-toggle-maximize";

                "Mod+Shift+H" = "column-move-left";
                "Mod+Shift+L" = "column-move-right";
                "Mod+Shift+J" = "window-move-or-workspace-down";
                "Mod+Shift+K" = "window-move-or-workspace-up";

                "XF86MonBrightnessUp" = "spawn brightnessctl set 10%+";
                "XF86MonBrightnessDown" = "spawn brightnessctl set 10%-";

                "Mod+comma" = "layout-scroll-left";
                "Mod+period" = "layout-scroll-right";
                "Mod+WheelUp" = "layout-scroll-left";
                "Mod+WheelDown" = "layout-scroll-right";
            };
            input = {
                focus.follows_mouse = "off";
                touchpad = {
                    natural_scroll = true;
                    accel_profile = "adaptive";
                    scroll_factor = 0.40;
                    sensitivity = 0.00;
                    scroll_method = "two_finger";
                };
                keyboard = {
                    layout = "us";
                    numlock_toggle = true;
                    repeat_rate = 30;
                    repeat_delay = 300;
                };
            };
            output.eDP-1.scale = 1.75;
            input.cursor.size = 28;
            layout.scrolling = {
                default_extent_fraction = 0.5; # default new column size
            };
            general = {
                show_cheatsheet = false;
                autostart = [
                    "${pkgs.swaybg}/bin/swaybg -i /home/${username}/wallpapers/default.jpg -m fill"
                ];
            };
            window_rule = [
                {
                    match.is_alone = true;
                    default_maximize = true;
                }
            ];
        };
    };
}
