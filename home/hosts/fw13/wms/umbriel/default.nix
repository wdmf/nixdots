{ ... }:
{
    imports = [
        ../../../../modules/umbriel
    ];

    programs.umbriel.settings = {
        output = {
            eDP-1 = {
                # mode = "2560x1440@165";
                position = [ 0 0 ];
                focus_at_startup = true;
                scale = 1.75;
            };
        };
    };
}
