{ lib, monitors, ... }:

let
    execOnStart = cmd: {
        _args = [
            "hyprland.start"
            (lib.generators.mkLuaInline
                "function() hl.exec_cmd(${lib.generators.toLua {} cmd}) end")
        ];
    };
in
    {
        wayland.windowManager.hyprland.settings.on = map execOnStart [
            ''hyprctl eval 'hl.get_monitor("${monitors.right}"):set_special_workspace("discord")';
              sleep 5 && discord''
            ''hyprctl dispatch 'hl.dsp.focus({ monitor = "${monitors.main}" })' ''
        ];
    }
