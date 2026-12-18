{ ... }:
{
    programs.umbriel.settings = {
        scratchpad = [
            {
                name = "games";
                capture_launches = false; # new windows won't open here. maybe need to change for some games.
                hide_when_empty = true;
                modal = true; # prevents clickthrough
                sticky = true; # stays up until minimized, regardless of refocus.
                layout.mode = "master";
            }
            {
                name = "discord";
                capture_launches = false;
                hide_when_empty = true;
                modal = true;
                sticky = true;
                layout.mode = "master";
            }
        ];
        output.DP-1.workspaces = ["1" "2" "3" "4"];
        workspace = [
            {
                name = "steam";
                persistent = true;
                home_output = "DP-1";
            }
        ];
    };
}
