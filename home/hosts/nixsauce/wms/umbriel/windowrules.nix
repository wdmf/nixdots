{ ... }:
{
    programs.umbriel.settings = {
        window_rule = [
            {
                match.app_id = "^steam_app_[0-9]+$";
                default_output = "DP-1";
                default_scratchpad = "games";
                default_floating = false;
                default_focused = true;
                background_render = true;
                tearing = true;
            }
            {
                match.app_id = "^discord$";
                default_output = "HDMI-A-1";
                default_scratchpad = "discord";
                default_floating = false;
                default_focused = true;
            }
            {
                match.app_id = "^steam$";
                default_output = "DP-1";
                default_workspace = "steam";
                default_floating = false;
                default_focused = false;
            }
        ];
    };
}
