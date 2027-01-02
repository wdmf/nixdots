# Describing a "mainland" for the liveable workspace area
# separate from named workspaces. The idea for this mainland
# is to completely segregate the two domains, where the mainland
# is accessible via a dedicated keybind, wherein navigation
# can be done with movement (focus) keys, like HJKL.
#
# IT IS IMPORTANT TO NEVER MANUALLY CREATE NUMBERED WORKSPACES
# IN USER CONFIG, SO AS TO NOT INTERFERE WITH THIS BEHAVIOUR.
#
# Everything here should be managed dynamically by the lua code in
# this file.
#
# Each connected monitor maintains an independent, ordered mainland
# of numbered workspaces, separate from named and special workspaces.
#
# Each mainland has at least two workspaces, with the last
# always being empty.

# Empty && inactive workspaces will be retired, other than
# the mandatory added empty workspace at the end of each mainland.
#
# Mainlands are initialized for each newly connected display,
# as well as those already present on startup.

# Occupied workspaces from a disconnected monitor will be
# migrated, preserving their relative order, as well as
# relevant window layouts. Empty monitors will be prioritized,
# starting with the user-defined primary in host config, followed
# by the other empty monitors in alphabetical order, then to the
# end of the primary if all have occupied workspaces.
#
# Mainland state is managed at runtime and rebuilt on config reload.
#
# Dedicated keybinds provide navigation and manipulation of the
# mainland independently of named and special workspaces.

{ lib, config, ... }:

let
    toLua = lib.generators.toLua { multiline = false; };

    primary = if config.hyprland.mainMonitor == null
        then "nil"
        else toLua config.hyprland.mainMonitor;
in
{
    wayland.windowManager.hyprland.extraConfig = ''
        do
            -- Minimum number of workspaces per 'mainland'.
            local minimum = 2
            -- primary monitor (if set in host config)
            local primary = ${primary}
            -- which monitor owns which numbered workspace
            local owners = {}
            -- highest numbered workspace ID
            local highest = 0
            -- last active numbered workspace per monitor
            local lastMainland = {}

            -- Check whether a workspace is empty or nonexistent
            local function isEmpty(id)
                local ws = hl.get_workspace(tostring(id))
                return not ws or ws.is_empty
            end

            -- Updates workspace persistence and remembers workspace ownership.
            local function setPersistent(id, monitor, persistent)
                if persistent and owners[id] == monitor then return end

                -- Create/update workspace rule to make workspace
                -- persistent on the specified monitor.
                hl.workspace_rule({
                    workspace = tostring(id),
                    monitor = monitor,
                    persistent = persistent
                })

                if persistent then
                    owners[id] = monitor
                else
                    owners[id] = nil
                end
            end

            -- Allocate unused workspace ID number
            local function allocateId()
                for _, ws in ipairs(hl.get_workspaces()) do
                    if ws.id then
                        highest = math.max(highest, ws.id)
                    end
                end

                -- WHY DOESN'T LUA SUPPORT '++'
                highest = highest + 1
                return highest
            end

            -- Change a workspace's ID while preserving contents
            local function changeId(from, to)
                local ws = hl.get_workspace(tostring(from))

                if not ws then
                    error("Mainland: workspace " .. from .. " does not exist")
                end

                hl.dispatch(hl.dsp.workspace.change_id({
                    workspace = tostring(from),
                    id = to
                }))

                if ws.id ~= to then
                    error("Mainland: could not change workspace ID " .. from)
                end
            end

            -- Appends a new workspace to a given mainland.
            -- Returns new highest workspace ID.
            local function appendWorkspace(monitor, ids)
                local id = allocateId()

                table.insert(ids, id)
                setPersistent(id, monitor, true)

                return id
            end

            local function rememberMainland(ws)
                if ws and ws.id and ws.id > 0 and ws.monitor then
                    lastMainland[ws.monitor.name] = ws
                end
            end

            -- Mainland management
            local function updateMainland(mon, ids)
                local active = mon.active_workspace
                rememberMainland(active)

                -- Makes sure that at least 2 workspaces exist
                while #ids < minimum do
                    appendWorkspace(mon.name, ids)
                end

                -- Makes sure that the last workspace is empty
                if not isEmpty(ids[#ids]) then
                    appendWorkspace(mon.name, ids)
                end

                -- Removes all empty && inactive workspaces
                -- other than the last one.
                for i = #ids -1, 1, -1 do
                    if #ids <= minimum then break end

                    local id = ids[i]

                    if isEmpty(id)
                        and (not active or active.id ~= id) then

                        table.remove(ids, i)
                        setPersistent(id, mon.name, false)
                    end
                end

                -- Preserves workspaces that are unaccounted for.
                -- i.e. automatically created workspaces on monitor connect.
                -- also useful for when config is reloaded.
                for _, id in ipairs(ids) do
                    setPersistent(id, mon.name, true)
                end
            end


            -- Migrates windows from a disconnected mainland.
            -- (belonging to a disconnected display)
            local function migrate(id, mon)
                local ws = hl.get_workspace(tostring(id))

                -- Retires empty or nonexistent workspaces
                if not ws or ws.is_empty then
                    setPersistent(id, mon.name, false)
                    return
                end

                -- Move the entire occupied workspace
                if not ws.monitor or ws.monitor.name ~= mon.name then
                    hl.dispatch(hl.dsp.workspace.move({
                        workspace = tostring(id),
                        monitor = mon.name
                    }))
                end

                if not ws.monitor or ws.monitor.name ~= mon.name then
                    error("Mainland: could not move workspace " .. id)
                end

                -- Change migrated workspace ID so that it appears
                -- at the end of the destination mainland.
                local newId = allocateId()
                changeId(id, newId)

                setPersistent(id, mon.name, false)
                setPersistent(newId, mon.name, true)
            end

            -- Helper function to determine where to send windows
            -- when a mainland is killed. Priority:
            -- empty primary -> empty monitor -> primary -> else
            local function selectDest(monitors, connected, retired)
                local occupied = {}
                local preferred = primary and connected[primary]

                -- identifies monitors with existing windows
                for _, window in ipairs(hl.get_windows()) do
                    local ws = window.workspace

                    if ws and ws.monitor and not retired[ws.id] then
                        occupied[ws.monitor.name] = true
                    end
                end

                -- prefer primary if empty
                if preferred and not occupied[preferred.name] then
                    return preferred
                end

                -- else, look for empty monitor
                for _, mon in ipairs(monitors) do
                    if not occupied[mon.name] then
                        return mon
                    end
                end

                -- fallback to primary, then first connected monitor
                return preferred or monitors[1]
            end

            -- Reconcile all mainlands.
            local function reconcile()
                -- Connected, non-mirrored monitors.
                local monitors = {}
                -- Monitors indexed by names
                local connected = {}
                -- Workspace IDs grouped by monitor
                local mainlands = {}
                -- Table of disconnected ws IDs
                local retired = {}
                -- Disconnected workspace IDs for ordered iteration
                local retiredIds = {}

                highest = 0

                -- find connected monitors and initialize mainlands
                for _, mon in ipairs(hl.get_monitors()) do
                    if not mon.is_mirror then
                        table.insert(monitors, mon)
                        connected[mon.name] = mon
                        mainlands[mon.name] = {}
                    end
                end

                if #monitors == 0 then return end

                table.sort(monitors, function(a, b)
                    return a.name < b.name
                end)

                -- Identify disconnected mainland workspaces.
                for id, name in pairs(owners) do
                    highest = math.max(highest, id)

                    if not connected[name] then
                        retired[id] = true
                        table.insert(retiredIds, id)
                    end
                end

                -- Consolidate disconnected mainlands.
                if #retiredIds > 0 then
                    table.sort(retiredIds)
                    local destination = selectDest(
                        monitors, connected, retired
                    )
                    for _, id in ipairs(retiredIds) do
                        migrate(id, destination)
                    end
                end

                -- Build mainlands from updated ws state
                for _, ws in ipairs(hl.get_workspaces()) do
                    if ws.id and ws.id > 0 then
                        highest = math.max(highest, ws.id)

                        if not retired[ws.id] and ws.monitor
                            and connected[ws.monitor.name] then

                            table.insert(
                                mainlands[ws.monitor.name],
                                ws.id
                            )
                        end
                    end
                end

                for _, ids in pairs(mainlands) do
                    table.sort(ids)
                end

                -- Resize each surviving mainland.
                for _, mon in ipairs(monitors) do
                    updateMainland(mon, mainlands[mon.name])
                end

                -- Leave retired workspaces if still active.
                if #retiredIds > 0 then
                    hl.exec_scheduled_prop_refresh_immediately()

                    for _, mon in ipairs(monitors) do
                        local active = mon.active_workspace

                        if active and retired[active.id] then
                            mon:set_workspace(
                                tostring(mainlands[mon.name][1])
                            )
                        end
                    end
                end
            end

            -- Combine simultaneous events into one update.
            -- Instead of running reconcile() for every individual
            -- event, queue them all into one execution 50ms later.
            local queued = false
            local function schedule()
                if queued then return end
                queued = true

                hl.timer(function()
                    queued = false
                    reconcile()
                end, { timeout = 50, type = "oneshot" })
            end

            -- returns ordered numbered ws on a given monitor
            local function getMainland(mon)
                local ids = {}

                for _, ws in ipairs(hl.get_workspaces()) do
                    if ws.id and ws.id > 0
                        and ws.monitor and ws.monitor.name == mon.name then
                        table.insert(ids, ws.id)
                    end
                end

                table.sort(ids)
                return ids
            end

            -- returns current monitor, mainland, and position
            local function currentPosition()
                local mon = hl.get_active_monitor()

                if not mon or mon.active_special_workspace then return end

                local current = mon.active_workspace

                if not current or not current.id or current.id <= 0 then
                    return
                end

                local ids = getMainland(mon)

                for i, id in ipairs(ids) do
                    if id == current.id then
                        return mon, ids, i
                    end
                end
            end

            mainland = {}

            -- focus next or previous mainland workspace
            function mainland.cycle(step)
                local mon, ids, i = currentPosition()

                if not i or not ids[i + step] then return end

                mon:set_workspace(tostring(ids[i + step]))
            end

            -- Insert an empty workspace before/after the current one
            function mainland.insert(step, focusNew)
                local mon, ids, i = currentPosition()

                if not i then return end

                local position
                if step > 0 then
                    position = i + 1
                else
                    position = i
                end

                for _, id in ipairs(ids) do
                    setPersistent(id, mon.name, true)
                end

                appendWorkspace(mon.name, ids)

                for j = #ids - 1, position, -1 do
                    changeId(ids[j], ids[j + 1])
                end

                hl.exec_scheduled_prop_refresh_immediately()

                if focusNew ~= false then
                    mon:set_workspace(tostring(ids[position]))
                end

                schedule()
            end

            -- swaps current workspace with the next/prev one
            function mainland.swap(step)
                local _, ids, i = currentPosition()

                if not i or not ids[i + step] then return end

                local a = ids[i]
                local b = ids[i + step]
                local temp = allocateId()

                changeId(a, temp)
                changeId(b, a)
                changeId(temp, b)

                schedule()
            end

            -- move window to next/prev workspace
            function mainland.moveWindow(step, window)
                local _, ids, i = currentPosition()

                if not i then return end

                if not window or not window.workspace
                    or window.workspace.id ~= ids[i] then
                    return
                end

                local target = ids[i + step]

                if not target and step < 0 and i == 1 then
                    target = ids[1]
                    mainland.insert(-1, false)
                end

                if not target then return end

                hl.dispatch(hl.dsp.window.move({
                    window = window,
                    workspace = tostring(target),
                    follow = true
                }))

                schedule()
            end

            -- Focus mainland on specified monitor, defaulting
            -- to the currently focused monitor, minimizing
            -- special workspace on target monitor.
            function mainland.focus(mon)
                mon = mon or hl.get_active_monitor()

                if not mon then return end

                if mon.active_special_workspace then
                    mon:set_special_workspace(nil)
                end

                hl.dispatch(hl.dsp.focus({ monitor = mon.name }))

                local current = mon.active_workspace

                -- return to the mainland if currently on a named workspace
                if not current or not current.id or current.id <= 0 then
                    local ids = getMainland(mon)
                    local target = ids[1]
                    local previous = lastMainland[mon.name]

                    if previous then
                        for _, id in ipairs(ids) do
                            if id == previous.id then
                                target = id
                                break
                            end
                        end
                    end

                    if target then
                        mon:set_workspace(tostring(target))
                    end
                end

                -- explicitly restore keyboard focus
                local ws = mon.active_workspace

                if ws and ws.last_window then
                    hl.dispatch(hl.dsp.focus({ window = ws.last_window }))
                end
            end

            function mainland.focusHome()
                mainland.focus(primary and hl.get_monitor(primary))
            end

            -- remember last mainland when switching workspaces
            hl.on("workspace.active", rememberMainland)

            -- run when any of these happen.
            for _, event in ipairs({
                "hyprland.start",
                "config.reloaded",
                "monitor.layout_changed",
                "window.open",
                "window.destroy",
                "window.move_to_workspace",
                "workspace.active",
                "workspace.created",
                "workspace.removed",
                "workspace.move_to_monitor"
            }) do
                hl.on(event, schedule)
            end
        end
    '';
}
