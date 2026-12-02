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

                    if ws and ws.tiled_layout == "master" then
                        hl.dispatch(hl.dsp.layout("${command}"))
                    end
                end
            '')
        ];
    };
in
{
    wayland.windowManager.hyprland.settings = {
        config.master = {
            mfact = 0.50;
            orientation = "left";
            new_status = "master";
        };
        bind = [
        ];
    };
}
