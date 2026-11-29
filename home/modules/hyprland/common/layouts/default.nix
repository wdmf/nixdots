{ lib, ... }:

let
    lua = lib.generators.mkLuaInline;
in

{
    imports = [
        ./master.nix
        ./scrolling.nix
    ];

    wayland.windowManager.hyprland.settings = {
        config.general.layout = "master";

        bind = [
            {
                _args = [
                    "SUPER + T"
                    (lua ''
                        function()
                            local ws = hl.get_active_special_workspace()
                                or hl.get_active_workspace()

                            if not ws then return end

                            local next_layout =
                                ws.tiled_layout == "master"
                                and "scrolling" or "master"

                            local selector

                            if ws.special then
                                selector = tostring(ws.name)
                            elseif ws.id > 0 then
                                selector = tostring(ws.id)
                            else
                                selector = "name:" .. tostring(ws.name)
                            end

                            hl.workspace_rule({
                                workspace = selector,
                                layout = next_layout
                            })
                        end
                    '')
                ];
            }
        ];
    };
}
