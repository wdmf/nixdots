{ ... }:
{
    programs.umbriel.settings.keybinds = {
        "Mod+G" = {
            action = "spawn umbriel msg output-focus-left; umbriel msg scratchpad-toggle games";
            repeat = false;
        };
        "Mod+Backslash" = {
            action = "spawn umbriel msg output-focus-right; umbriel msg scratchpad-toggle discord";
            repeat = false;
        };
        "Mod+S" = {
            action = "workspace-switch steam";
            repeat = false;
        };
        "Mod+1" = "workspace-switch 1";
        "Mod+2" = "workspace-switch 2";
        "Mod+3" = "workspace-switch 3";
        "Mod+4" = "workspace-switch 4";
    };
}
