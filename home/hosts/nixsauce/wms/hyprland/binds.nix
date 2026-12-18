{ lib, ... }:

let
    lua = lib.generators.mkLuaInline;

    bindWith = key: action: options: {
        _args = [
            key
            (lua action)
        ] ++ lib.optional (options != null) options;
    };
    bind = key: action: bindWith key action null;

    # Sets keybinds for focusing/moving to workspaces 1 - 9
    workspaceBinds = lib.concatMap (ws: [
        (bind "SUPER + ${toString ws}"
            ''hl.dsp.focus({workspace = "${toString ws}"})'')
        (bind "SUPER + SHIFT + ${toString ws}"
            ''hl.dsp.window.move({workspace = "${toString ws}"})'')
    ]) (lib.range 1 9);

in
    {
    wayland.windowManager.hyprland.settings.bind = [
    # Programs
    (bind "SUPER + RETURN" ''hl.dsp.exec_cmd("alacritty")'')
    (bind "SUPER + B" ''hl.dsp.exec_cmd("firefox")'')

    # Kill
    (bind "SUPER + SHIFT + C" "hl.dsp.window.close()")

    # Focus
    (bind "SUPER + H" ''hl.dsp.focus({direction = "left"})'')
    (bind "SUPER + J" ''hl.dsp.focus({direction = "down"})'')
    (bind "SUPER + K" ''hl.dsp.focus({direction = "up"})'')
    (bind "SUPER + L" ''hl.dsp.focus({direction = "right"})'')

    # Move
#    (bind "SUPER + SHIFT + H" ''hl.dsp.window.move({direction = "left"})'')
#    (bind "SUPER + SHIFT + J" ''hl.dsp.window.move({direction = "down"})'')
#    (bind "SUPER + SHIFT + K" ''hl.dsp.window.move({direction = "up"})'')
#    (bind "SUPER + SHIFT + L" ''hl.dsp.window.move({direction = "right"})'')

    # Drag window
    (bindWith "SUPER + mouse:272" "hl.dsp.window.drag()" {mouse = true;})

    # Workspaces
] ++ workspaceBinds;
}
