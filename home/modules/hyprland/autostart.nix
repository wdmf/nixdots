{ lib, config, ... }:

# This file contains a builder for a list of autostart Lua code.
# config.option.autostart can be set to a list of Lua code to autostart.

let
    toLua = lib.generators.toLua { multiline = false; };
    exec = cmd: "hl.exec_cmd(${toLua cmd })";
in
{
    options.hyprland.autostart = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "List of Lua autostart commands";
    };

    config = {
        wayland.windowManager.hyprland.settings.on = [{
            _args = [
                "hyprland.start"
                (lib.generators.mkLuaInline ''
                    function()
                        ${lib.concatStringsSep "\n" config.hyprland.autostart}
                    end
                '')
            ];
        }];

        # Global autoexec commands
        hyprland.autostart = lib.mkBefore ([
            # Raw Lua code
            #''hl.dispatch(hl.dsp.focus({ monitor = "DP-1" }))''
        ] ++ map exec [
            # Shell commands
            #"firefox & discord && steam"
            #"myAwesomeProgram.sh"
        ]);
    };
}
