{ lib, monitors, ... }:

let
    toLua = lib.generators.toLua { multiline = false; };
    exec = cmd: "hl.exec_cmd(${toLua cmd})";
in
    {
        # Raw Lua code goes here
        hyprland.autostart = [''
            local mon = hl.get_monitor(${toLua monitors.right})

            if mon then
                mon:set_special_workspace("discord")
            end
        ''] ++ map exec [
            # Commands to execute
            "sleep 5 && discord"
            "sleep 5 && steam"
        ];
    }
