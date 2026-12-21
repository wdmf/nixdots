{ lib, ... }:

{
    wayland.windowManager.hyprland = {
        settings = {
            config.scrolling = {
                column_width = 0.5;
                wrap_focus = false;
                wrap_swapcol = false;
            };
        };

        # Automatically set scroll direction based on orientation
        extraConfig = ''
            local function updateScrollingDirection()
                for _, mon in ipairs(hl.get_monitors()) do
                    local width = mon.width
                    local height = mon.height

                    if mon.transform % 2 == 1 then
                        width, height = height, width
                    end

                    hl.workspace_rule({
                        -- Also just learned this; .. is concatenation.
                        workspace = "m[" .. mon.name .. "]",
                        layout_opts = {
                            -- Just learned about this; weird-ass ternary.
                            direction = height > width and "down" or "right"
                        }
                    })
                end
            end

            hl.on("hyprland.start", updateScrollingDirection)
            hl.on("config.reloaded", updateScrollingDirection)
            hl.on("monitor.layout_changed", updateScrollingDirection)
        '';
    };
}
