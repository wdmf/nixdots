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
        config.scrolling = {
            column_width = 0.5;
            direction = "right";
            wrap_focus = false;
            wrap_swapcol = false;
        };

        bind = [
            (bind "SUPER + SHIFT + H" ''hl.dsp.layout("swapcol l")'')
            (bind "SUPER + SHIFT + L" ''hl.dsp.layout("swapcol r")'')

            # These two don't quite work how I'd expect.
            # More experimenting to be done.
            (bind "SUPER + SHIFT + J" ''hl.dsp.layout("consume")'')
            (bind "SUPER + SHIFT + K" ''hl.dsp.layout("expel")'')
        ];
    };
}
