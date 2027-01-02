{ lib }:

rec {
    toLua = lib.generators.toLua { multiline = false; };

    dsp = name: args:
    lib.generators.mkLuaInline
    "hl.dsp.${name}(${lib.concatMapStringsSep ", " toLua args})";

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

    # Helper function for focusing ends of scroll tape
    scrollFocusEdge = edge:
        # Ensure that only either of these 2 values are passed.
        assert builtins.elem edge [ "start" "end" ];
        lib.generators.mkLuaInline ''
            function()
                local mon = hl.get_active_monitor()

                if not mon then return end

                local ws = mon.active_special_workspace or mon.active_workspace

                if not ws or ws.tiled_layout ~= "scrolling" then return end

                local width = mon.width
                local height = mon.height

                if mon.transform % 2 == 1 then
                    width, height = height, width
                end

                local axis = height > width and "y" or "x"
                local target

                for _, win in ipairs(hl.get_workspace_windows(ws)) do
                    if not win.floating then
                        if not target or win.at[axis] ${if edge == "start" then "<" else ">"} target.at[axis] then
                            target = win
                        end
                    end
                end

                if target then
                    hl.dispatch(hl.dsp.focus({ window = target }))
                end
            end
        '';

    # Helper function for moving focused window to ends of scroll tape
    scrollMoveEdge = edge:
        assert builtins.elem edge [ "start" "end" ];
        guardedMove ''
            local mon = hl.get_active_monitor()
            local ws = window.workspace

            if not mon or not ws or window.floating
                or ws.tiled_layout ~= "scrolling" then return end

            local width = mon.width
            local height = mon.height

            if mon.transform % 2 == 1 then
                width, height = height, width
            end

            local axis = height > width and "y" or "x"
            local targets = {}

            for _, win in ipairs(hl.get_workspace_windows(ws)) do
                if not win.floating and
                    win.at[axis] ${if edge == "start" then "<" else ">"} window.at[axis] then

                    table.insert(targets, win)
                end
            end

            table.sort(targets, function(a, b)
                return a.at[axis] ${if edge == "start" then ">" else "<"} b.at[axis]
            end)

            for _, target in ipairs(targets) do
                hl.dispatch(hl.dsp.window.swap({
                    window = window,
                    target = target
                }))
            end

            if #targets > 0 then
                hl.dispatch(hl.dsp.focus({ window = window }))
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

    # Used for calling back to global mainland table in mainland.nix.
    mainlandAction = name: args: lib.generators.mkLuaInline
        "function() mainland.${name}(${lib.concatMapStringsSep ", " toLua args}) end";

    # Helper for moving a window within a mainland.
    mainlandMove = step: guardedMove ''
        mainland.moveWindow(${toLua step}, window)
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
        local mon = hl.get_active_monitor()
        local ws = hl.get_active_workspace()
        local win = hl.get_active_window()

        if not mon or not ws or not win or win.floating
            or ws.tiled_layout ~= "scrolling" then return end

        local width = mon.width
        local height = mon.height

        if mon.transform % 2 == 1 then
            width, height = height, width
        end

        local portrait = height > width
        local axis = portrait and "y" or "x"
        local prevDir = portrait and "u" or "l"

        local hasPrevWin = false
        local hasNextWin = false

        for _, w in ipairs(hl.get_workspace_windows(ws)) do
            if not w.floating then
                if w.at[axis] < win.at[axis] then
                    hasPrevWin = true
                elseif w.at[axis] > win.at[axis] then
                    hasNextWin = true
                end
            end
        end

        hl.dispatch(hl.dsp.layout("colresize -conf"))

        if hasPrevWin and not hasNextWin then
            hl.dispatch(hl.dsp.layout("focus " .. prevDir))
            hl.dispatch(hl.dsp.focus({ window = win }))
        end
    end
'';

    # Mainland actions
    focusMainland = mainlandAction "focus" [];
    focusHome = mainlandAction "focusHome" [];
    focusWorkspaceNext = mainlandAction "cycle" [ 1 ];
    focusWorkspacePrev = mainlandAction "cycle" [ (-1) ];
    insertWorkspaceAfter = mainlandAction "insert" [ 1 ];
    insertWorkspaceBefore = mainlandAction "insert" [ (-1) ];
    swapWorkspaceNext = mainlandAction "swap" [ 1 ];
    swapWorkspacePrev = mainlandAction "swap" [ (-1) ];
    moveToWorkspaceNext = mainlandMove 1;
    moveToWorkspacePrev = mainlandMove (-1);

    # Focus
    focusDirection = dir: dsp "focus" [ { direction = dir; } ];
    focusWorkspace = id: dsp "focus" [ { workspace = toString id; } ];
    focusMonitor = mon: dsp "focus" [ { monitor = mon; } ];
    focusMonLeft = focusMonitor "l";
    focusMonRight = focusMonitor "r";
    focusLeft = byOrientation "l" focusDirection focusWorkspacePrev;
    focusRight = byOrientation "r" focusDirection focusWorkspaceNext;
    focusUp = byOrientation "u" focusDirection focusWorkspacePrev;
    focusDown = byOrientation "d" focusDirection focusWorkspaceNext;
    focusScrollStart = scrollFocusEdge "start";
    focusScrollEnd = scrollFocusEdge "end";

    # Move windows
    swapDirection = dir: dsp "window.swap" [ { direction = dir; } ];
    moveToMonLeft = moveToMonitor "l";
    moveToMonRight = moveToMonitor "r";
    moveLeft = byOrientation "l" swapDirection moveToWorkspacePrev;
    moveRight = byOrientation "r" swapDirection moveToWorkspaceNext;
    moveUp = byOrientation "u" swapDirection moveToWorkspacePrev;
    moveDown = byOrientation "d" swapDirection moveToWorkspaceNext;
    moveScrollStart = scrollMoveEdge "start";
    moveScrollEnd = scrollMoveEdge "end";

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
