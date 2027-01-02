{ nixosConfig, ... }:

{
    wayland.windowManager.hyprland.settings.config = {

        input = {
            # Focus only follows cursor on click
            follow_mouse = 2;
            accel_profile = "adaptive";
            sensitivity = -0.65;
            touchpad.natural_scroll = true;

            # Scroll speed
            scroll_factor = 1.0; #UNTESTED
            touchpad.scroll_factor = 0.40;

            # Keyboard settings
            numlock_by_default = true;
            repeat_rate = 30;
            repeat_delay = 300;
        };

        cursor.no_warps = true;

        # Prevents focus from wrapping when at edge of display
        general.no_focus_fallback = true;

        # Prevents standard movement from going between displays
        binds.window_direction_monitor_fallback = false;

        misc = {
            middle_click_paste = false;
            mouse_move_focuses_monitor = false;
        };
    };
}
