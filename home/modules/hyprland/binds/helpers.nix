{ lib }:

rec {
    toLua = lib.generators.toLua { multiline = false; };

    dsp = name: args:
    lib.generators.mkLuaInline
    "hl.dsp.${name}(${lib.concatMapStringsSep ", " toLua args})";

    # Lua function for next/prev numbered workspace.
    # Hyprland doesn't natively support ignoring named workspaces.
    relativeWorkspace = step: dispatcher: ''
        local monitor = hl.get_active_monitor()
        local current = hl.get_active_workspace()
        local ids = {}

        if not monitor or not current then return end
        if not current.id or current.id <= 0 then return end

        for _, ws in ipairs(hl.get_workspaces()) do
            if ws.id and ws.id > 0 and ws.monitor and ws.monitor.id == monitor.id then
                table.insert(ids, ws.id)
            end
        end

        if #ids == 0 then return end

        table.sort(ids)

        local target

        for i, id in ipairs(ids) do
            if id == current.id then
                target = ids[i + ${toString step}]
                break
            end
        end

        if target then
            hl.dispatch(hl.dsp.${dispatcher}({
                workspace = tostring(target)
            }))
        end
    '';

    # Helper function to perform action based on monitor orientation.
    # Useful for dynamically changing keybinds for scrolling layout.
    # Decides whether to process a window action or a workspace action
    # based on the given input and orientation of the display.
    # This is because horizonal monitors scroll horizontally, and
    # vertical ones, vertically, with workspaces moving top-down or
    # left-to-right, respectively.
    byOrientation = dir: windowAction: workspaceAction:
        # This first line just makes sure that we're only passing these values.
        assert builtins.elem dir [ "l" "r" "u" "d" ];
        lib.generators.mkLuaInline ''
            function()
                local mon = hl.get_active_monitor()

                if not mon then return end

                local width = mon.width
                local height = mon.height

                if mon.transform % 2 == 1 then
                    width, height = height, width
                end

                local portrait = height > width
                local vertical = ${toLua (builtins.elem dir [ "u" "d" ])}

                if portrait == vertical then
                    hl.dispatch(${toLua (windowAction dir)})
                else
                    local action = ${toLua workspaceAction}
                    action()
                end
            end
        '';

    mkBind = keys: action: {
        _args = [ keys ] ++ (
            if builtins.isList action
            then action
            else [ action ]
            );
        };
    mkBinds = lib.mapAttrsToList mkBind;

    # Checks whether "+nomove" tag is set in windowrule,
    # if yes, move functions created with this won't be able
    # to move the matching windows.
    # Basically, don't process move if "+nomove" set.
    guardedMove = moveFunc: lib.generators.mkLuaInline ''
        function()
            local window = hl.get_active_window()

            if not window then return end

            for _, tag in ipairs(window.tags) do
                if tag == "nomove" or tag == "nomove*" then
                    return
                end
            end

            ${moveFunc}
        end
    '';

    moveToWorkspace = id: guardedMove ''
        hl.dispatch(hl.dsp.window.move({
            workspace = ${toLua (toString id)}
        }))
    '';

    # Logic required in order to check if there is
    # a monitor to move to. Otherwise errors.
    moveToMonitor = mon: guardedMove ''
        local target = hl.get_monitor(${toLua mon})

        if not target then return end

        hl.dispatch(hl.dsp.window.move({
            monitor = target.name
        }))
    '';

    moveRelativeWorkspace = step:
        guardedMove (relativeWorkspace step "window.move");
    cycleWorkspace = step: lib.generators.mkLuaInline ''
        function()
            ${relativeWorkspace step "focus"}
        end
    '';

    ######################
    ### Bind shorthand ###
    ######################

    # General
    exec = cmd: dsp "exec_cmd" [ cmd ];
    kill = dsp "window.close" [];
    float = dsp "window.float" [];

    # Really weird workaround for column maximization,
    # as tape clamping is not available in this release.
    scrollToggleMaximize = lib.generators.mkLuaInline ''
        function()
            local ws = hl.get_active_workspace()
            local win = hl.get_active_window()

            if not win or ws.tiled_layout ~= "scrolling" then return end
            local hasLeftWin = false
            local hasRightWin = false

            for _, w in ipairs(hl.get_workspace_windows(ws)) do
                if not w.floating then
                    if w.at.x < win.at.x then
                        hasLeftWin = true
                    elseif w.at.x > win.at.x then
                        hasRightWin = true
                    end
                end
            end

            hl.dispatch(hl.dsp.layout("colresize -conf"))

            if hasLeftWin and not hasRightWin then
                hl.dispatch(hl.dsp.layout("focus l"))
                hl.dispatch(hl.dsp.focus({ window = win}))
            end
        end
    '';

    # Focus
    focusDirection = dir: dsp "focus" [ { direction = dir; } ];
    focusWorkspace = id: dsp "focus" [ { workspace = toString id; } ];
    focusMonitor = mon: dsp "focus" [ { monitor = mon; } ];
    focusWorkspaceNext = cycleWorkspace 1;
    focusWorkspacePrev = cycleWorkspace (-1);
    focusMonLeft = focusMonitor "l";
    focusMonRight = focusMonitor "r";
    focusLeft = byOrientation "l" focusDirection focusWorkspacePrev;
    focusRight = byOrientation "r" focusDirection focusWorkspaceNext;
    focusUp = byOrientation "u" focusDirection focusWorkspacePrev;
    focusDown = byOrientation "d" focusDirection focusWorkspaceNext;
    focusMainland = lib.generators.mkLuaInline ''
        function()
            local currentMon = hl.get_active_monitor()

            if not currentMon then return end

            local ws = currentMon.active_workspace

            if ws and ws.id and ws.id > 0 then return end

            local id = mainlandHistory and mainlandHistory[currentMon.name]

            if id then
                hl.dispatch(hl.dsp.focus({ workspace = tostring(id) }))
            end
        end
    '';

    # Move windows
    swapDirection = dir: dsp "window.swap" [ { direction = dir; } ];
    moveToWorkspaceNext = moveRelativeWorkspace 1;
    moveToWorkspacePrev = moveRelativeWorkspace (-1);
    moveToMonLeft = moveToMonitor "l";
    moveToMonRight = moveToMonitor "r";
    moveLeft = byOrientation "l" swapDirection moveToWorkspacePrev;
    moveRight = byOrientation "r" swapDirection moveToWorkspaceNext;
    moveUp = byOrientation "u" swapDirection moveToWorkspacePrev;
    moveDown = byOrientation "d" swapDirection moveToWorkspaceNext;

    # Mouse
    mouseDrag = [ (dsp "window.drag" []) { mouse = true; } ];
    mouseResize = [ # Script required to only allow floating windows.
        (lib.generators.mkLuaInline ''
            function()
                local window = hl.get_active_window()

                if not window or not window.floating then return end

                hl.dispatch(hl.dsp.window.resize())
            end
        '')
        { mouse = true; }
    ];

    # Special workspaces
    toggleSpecialWorkspace = name: dsp "workspace.toggle_special" [ name ];
    toggleSpecialOnMonitor = name: mon: lib.generators.mkLuaInline ''
        function()
            if not hl.get_monitor(${toLua mon}) then return end

            hl.dispatch(hl.dsp.focus({ monitor = ${toLua mon} }))
            hl.dispatch(hl.dsp.workspace.toggle_special(${toLua name}))
        end
    '';
    focusSpecialOnMonitor = name: mon: lib.generators.mkLuaInline ''
        function()
            local target = hl.get_monitor(${toLua mon})

            if not target then return end

            local ws = target.active_special_workspace

            if not ws or ws.name ~= ${toLua "special:${name}"} then
                target:set_special_workspace(${toLua name})
            end

            hl.dispatch(hl.dsp.focus({ monitor = target.name }))

            -- Explicitly focuses last window on workspace
            -- proper keyboard focus.
            ws = target.active_special_workspace

            if ws and ws.last_window then
                hl.dispatch(hl.dsp.focus({ window = ws.last_window }))
            end
        end
    '';
    minimizeSpecialWorkspace = name: lib.generators.mkLuaInline ''
        function()
            for _, mon in ipairs(hl.get_monitors()) do
                local ws = mon.active_special_workspace

                if ws and ws.name == ${toLua "special:${name}"} then
                    mon:set_special_workspace(nil)
                    return
                end
            end
        end
    '';
}


