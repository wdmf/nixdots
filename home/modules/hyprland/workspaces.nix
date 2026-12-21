{ ... }:

{
    # Describing a "mainland" for the liveable workspace area
    # separate from named workspaces. The idea for this mainland
    # is to completely segregate the two domains, where the mainland
    # is accessible via a dedicated keybind, wherein navigation
    # can be done with movement (focus) keys, like HJKL.
    wayland.windowManager.hyprland.extraConfig = ''
        mainlandHistory = mainlandHistory or {}

        local function rememberMainland(ws)
            if ws and ws.id and ws.id > 0 and ws.monitor then
                mainlandHistory[ws.monitor.name] = ws.id
            end
        end

        local function initMainland()
            for _, mon in ipairs(hl.get_monitors()) do
                rememberMainland(mon.active_workspace)
            end
        end

        hl.on("workspace.active", rememberMainland)
        hl.on("hyprland.start", initMainland)
        hl.on("config.reloaded", initMainland)
    '';
}
