{ lib, monitors, ... }:

let
    helpers = import ../../../modules/hyprland/binds/helpers.nix { inherit lib; };

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = with helpers; mkBinds {
            "${mod} + BACKSLASH" = focusSpecialOnMonitor "discord" monitors.right;
            "${mod} + SHIFT + BACKSLASH" = minimizeSpecialWorkspace "discord";
            "${mod} + G" = toggleSpecialOnMonitor "games" monitors.main;
            "${mod} + S" = focusWorkspace "steam";
        };
    }
