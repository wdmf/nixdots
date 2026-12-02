{ lib, ... }:

let
    lua = lib.generators.mkLuaInline;

    bind = key: command: {
        _args = [
            key
            (lua ''
                function()
                    local ws = hl.get_active_special_workspace()
                        or hl.get_active_workspace()

                    if ws and ws.tiled_layout == "scrolling" then
                        hl.dispatch(hl.dsp.layout("${command}"))
                    end
                end
            '')
        ];
    };
in

{
    wayland.windowManager.hyprland.settings.config = {
        scrolling = {
            column_width = 0.5;
            direction = "right";
            focus_fit_method = 1;
        };

        bind = [
            # Scroll layout
            (bind "SUPER + CTRL + H" "move -col")
            (bind "SUPER + CTRL + L" "move +col")

            # Move windows in & out of columns
            (bind "SUPER + CTRL + J" "consume")
            (bind "SUPER + CTRL + K" "expel")
        ];
    };
}
