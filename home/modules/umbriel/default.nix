{ lib, nixosConfig, username, pkgs, inputs, ... }:

{
    imports = [
        inputs.umbriel.homeModules.default
    ] ++ lib.optionals nixosConfig.isLaptop [
        ./laptop.nix
    ];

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
                "Mod+Q" = {
                    action = "spawn fuzzel";
                    repeat = false;
                };
                "Mod+P" = {
                    action = "workspace-focus-last"; # (p)revious
                    repeat = false;
                };
                "Mod+W" = {
                    action = "window-toggle-maximize"; # (w)idth
                    repeat = false;
                };

                "Mod+H" = "window-focus-left";
                "Mod+L" = "window-focus-right";
                "Mod+J" = "window-focus-or-workspace-down";
                "Mod+K" = "window-focus-or-workspace-up";
                "Mod+comma" = "output-focus-left";
                "Mod+period" = "output-focus-right";

                "Mod+Shift+H" = "column-move-left";
                "Mod+Shift+L" = "column-move-right";
                "Mod+Shift+J" = "window-move-or-workspace-down";
                "Mod+Shift+K" = "window-move-or-workspace-up";
                "Mod+Shift+comma" = "column-move-to-output-left";
                "Mod+Shift+period" = "column-move-to-output-right";

                #"Mod+WheelUp" = "layout-scroll-left";
                #"Mod+WheelDown" = "layout-scroll-right";
            };
            input = {
                focus.follows_mouse = "off";
                keyboard = {
                    layout = "us";
                    numlock_toggle = true;
                    repeat_rate = 30;
                    repeat_delay = 300;
                };
                touchpad = {
                    natural_scroll = true;
                    accel_profile = "adaptive";
                    scroll_factor = 0.40;
                    sensitivity = 0.00;
                    scroll_method = "two_finger";
                };
                mouse = {
                    sensitivity = -0.40;
                    accel_profile = "adaptive";
                    #scroll_button = "MouseMiddle";
                    #scroll_button_lock = true;
                };
                middle_click_paste = false;
                cursor.size = 28;
            };
            layout.scrolling = {
                default_extent_fraction = 0.5; # default new column size
            };
            general = {
                show_cheatsheet = false;
                #autostart = [
                #    "${pkgs.swaybg}/bin/swaybg -i /home/${username}/wallpapers/default.jpg -m fill"
                #];
            };
            # global window rule to have a window take up
            # the whole screen if it's alone, rather than
            # just 1 column.
            window_rule = [
                {
                    match.is_alone = true;
                    default_maximize = true;
                }
            ];
        };
    };
}
