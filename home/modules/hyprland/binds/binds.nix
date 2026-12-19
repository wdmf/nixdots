{ lib, ... }:
let
    inherit (import ./helpers.nix { inherit lib; })
    mkBinds exec kill float focusWorkspace moveToWorkspace
    focusDirection swapDirection toggleSpecialWorkspace
    workspaceNext workspacePrev toggleSpecialOnMonitor
    focusMonRight focusMonLeft moveToMonRight moveToMonLeft;

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = mkBinds {
            "${mod} + RETURN" = exec "alacritty";
            "${mod} + B" = exec "firefox";
            "${mod} + Q" = exec "fuzzel";
            "${mod} + SHIFT + C" = kill;

            "${mod} + H" = focusDirection "left";
            "${mod} + L" = focusDirection "right";
            "${mod} + J" = workspaceNext;
            "${mod} + K" = workspacePrev;

            "${mod} + SHIFT + H" = swapDirection "left";
            "${mod} + SHIFT + J" = swapDirection "down";
            "${mod} + SHIFT + K" = swapDirection "up";
            "${mod} + SHIFT + L" = swapDirection "right";

            "${mod} + 1" = focusWorkspace "1";
            "${mod} + 2" = focusWorkspace "2";
            "${mod} + 3" = focusWorkspace "3";
            "${mod} + 4" = focusWorkspace "4";

            "${mod} + SHIFT + 1" = moveToWorkspace "1";
            "${mod} + SHIFT + 2" = moveToWorkspace "2";
            "${mod} + SHIFT + 3" = moveToWorkspace "3";
            "${mod} + SHIFT + 4" = moveToWorkspace "4";

            "${mod} + COMMA" = focusMonLeft;
            "${mod} + PERIOD" = focusMonRight;
            "${mod} + SHIFT + COMMA" = moveToMonLeft;
            "${mod} + SHIFT + PERIOD" = moveToMonRight;
        };
    }
