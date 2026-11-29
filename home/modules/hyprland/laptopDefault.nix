{ lib, ... }:

let
    lua = lib.generators.mkLuaInline;

    bind = key: action: {
        _args = [
            key
            (lua action)
        ];
    };
in

    {
        wayland.windowManager.hyprland.settings = {
            bind = [
            # Brightness
            (bind "XF86MonBrightnessUp"
            ''hl.dsp.exec_cmd("brightnessctl set 10%+")'')
            (bind "XF86MonBrightnessDown"
            ''hl.dsp.exec_cmd("brightnessctl set 10%-")'')
        ];

        config = {
            input.touchpad.natural_scroll = true;
        };
    };
}
