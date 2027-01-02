{ lib, ... }:
let
    helpers = import ./helpers.nix { inherit lib; };

    mod = "SUPER";
in
    {
        wayland.windowManager.hyprland.settings.bind = with helpers; mkBinds {

            # General
            "${mod} + RETURN" = exec "alacritty";
            "${mod} + B" = exec "firefox";
            "${mod} + Q" = exec "fuzzel";
            "${mod} + SHIFT + C" = kill;
            "${mod} + M" = scrollToggleMaximize;

            # Focus
            "${mod} + H" = focusLeft;
            "${mod} + L" = focusRight;
            "${mod} + J" = focusDown;
            "${mod} + K" = focusUp;
            "${mod} + COMMA" = focusMonLeft;
            "${mod} + PERIOD" = focusMonRight;

            # Move windows
            "${mod} + SHIFT + H" = moveLeft;
            "${mod} + SHIFT + L" = moveRight;
            "${mod} + SHIFT + J" = moveDown;
            "${mod} + SHIFT + K" = moveUp;
            "${mod} + SHIFT + COMMA" = moveToMonLeft;
            "${mod} + SHIFT + PERIOD" = moveToMonRight;

            # Mainland
            "${mod} + GRAVE" = focusMainland;
            "${mod} + BACKSLASH" = focusHome;
            "${mod} + N" = swapWorkspaceNext;
            "${mod} + P" = swapWorkspacePrev;
            "${mod} + SHIFT + N" = insertWorkspaceAfter;
            "${mod} + SHIFT + P" = insertWorkspaceBefore;

            # Mouse
            "${mod} + mouse:272" = mouseDrag;
            "${mod} + mouse:273" = mouseResize;

        };
    }
