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

    # Focus
    focusDirection = dir: dsp "focus" [ { direction = dir; } ];
    focusWorkspace = id: dsp "focus" [ { workspace = toString id; } ];
    focusMonitor = mon: dsp "focus" [ { monitor = mon; } ];
    focusWorkspaceNext = cycleWorkspace 1;
    focusWorkspacePrev = cycleWorkspace (-1);
    focusMonLeft = focusMonitor "l";
    focusMonRight = focusMonitor "r";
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


