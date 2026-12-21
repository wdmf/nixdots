{ lib, monitors, ... }:

let
    helpers = import ../../../../modules/hyprland/binds/helpers.nix { inherit lib; };

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = with helpers; mkBinds {
            "${mod} + BACKSLASH" = toggleSpecialOnMonitor "discord" monitors.right;
        };
    }
