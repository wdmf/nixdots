{ lib, config, ... }:

# This file contains a builder for a list of autostart Lua code,
# appending a focus to the primary monitor at the end, if a
# primary is set; ensuring that the move to the main display
# is always the final action on boot.
let
    toLua = lib.generators.toLua { multiline = false; };
    primary = config.displays.primary;
in
{
    options.hyprland.autostart = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "List of Lua autostart lines";
    };

    config.wayland.windowManager.hyprland.settings.on = [
        {
            _args = [
                "hyprland.start"
                (lib.generators.mkLuaInline ''
                    function()
                        ${lib.concatStringsSep "\n" config.hyprland.autostart}

                        ${lib.optionalString (primary != null) ''
                            local target = hl.get_monitor(${toLua primary})

                            if target then
                                hl.dispatch(hl.dsp.focus({
                                    monitor = target.name
                                }))
                            end
                        ''}
                    end
                '')
            ];
        }
    ];
}
