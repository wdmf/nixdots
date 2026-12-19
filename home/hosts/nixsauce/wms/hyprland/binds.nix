{ lib, monitors, ... }:

let
    inherit (import ../../../../modules/hyprland/binds/helpers.nix { inherit lib; })
    mkBinds toggleSpecialOnMonitor;

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = mkBinds {
            "${mod} + BACKSLASH" = toggleSpecialOnMonitor "discord" monitors.right;
        };
    }
