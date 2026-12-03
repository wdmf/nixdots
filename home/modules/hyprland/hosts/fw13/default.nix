{ ... }:

{
    imports = [
        # Imports hyprland/default.nix.
        # Device-specific hyprland needs/overrides should go here.
        ../../default.nix
    ];

    wayland.windowManager.hyprland.settings.device = [
        {
            name = "pixa3854:00-093a:0274-touchpad";
            sensitivity = -0.05;
        }
    ];
}
