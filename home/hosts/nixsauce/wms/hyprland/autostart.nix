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
            ''hyprctl dispatch 'hl.dsp.focus({ monitor = "${monitors.right}" })';
              hyprctl dispatch 'hl.dsp.workspace.toggle_special("discord")';
              hyprctl dispatch 'hl.dsp.focus({ monitor = "${monitors.main}" })';
              sleep 5 && discord''
        ];
    }
