{ lib, monitors, ... }:

let
    helpers = import ../../../modules/hyprland/binds/helpers.nix { inherit lib; };

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = with helpers; mkBinds {
            "${mod} + D" = focusSpecialOnMonitor "discord" monitors.right;
            "${mod} + SHIFT + D" = minimizeSpecialWorkspace "discord";
            "${mod} + G" = toggleSpecialOnMonitor "games" monitors.main;
            "${mod} + S" = focusWorkspace "steam";
        };
    }
