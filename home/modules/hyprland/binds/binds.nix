{ lib, ... }:
let
    helpers = import ./helpers.nix { inherit lib; };

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = with helpers; mkBinds {
            "${mod} + RETURN" = exec "alacritty";
            "${mod} + B" = exec "firefox";
            "${mod} + Q" = exec "fuzzel";
            "${mod} + SHIFT + C" = kill;

            "${mod} + H" = focusDirection "left";
            "${mod} + L" = focusDirection "right";
            "${mod} + J" = focusWorkspaceNext;
            "${mod} + K" = focusWorkspacePrev;

            "${mod} + SHIFT + H" = swapDirection "left";
            "${mod} + SHIFT + L" = swapDirection "right";
            "${mod} + SHIFT + J" = moveToWorkspaceNext;
            "${mod} + SHIFT + K" = moveToWorkspacePrev;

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
