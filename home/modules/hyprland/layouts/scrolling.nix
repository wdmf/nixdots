{ lib, ... }:

{
    wayland.windowManager.hyprland = {
        settings = {
            config.scrolling = {
                column_width = 0.5;
                wrap_focus = false;
                wrap_swapcol = false;

                # Required for "toggling" half/full-width with a bind.
                explicit_column_widths = "0.5,1.0";
                # This setting apparently doesn't yet exist in this version of hyprland.
                # I feel like it might remove the need for most of the code in my
                # scrollToggleMaximize bind helper.
                # Check this out again when hyprland updates, I guess.
                # Kinda silly that it's documented, but not implemented in the main build.
                #focus_fit_method = 2;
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
