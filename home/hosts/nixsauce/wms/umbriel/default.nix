{ ... }:
{
    imports = [
        ../../../../modules/umbriel
    ];

    programs.umbriel.settings = {
        output = {
            DP-1 = {
                mode = "2560x1440@165";
                position = [ 0 0 ];
                focus_at_startup = true;
                scale = 1.0;
            };
            HDMI-A-1 = {
                mode = "2560x1440@75";
                transform = "90";
                scale = 1.0;
            };
        };
   };
}
