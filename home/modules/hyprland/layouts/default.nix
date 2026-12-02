{ ... }:

{
    imports = [
        ./scrolling.nix
    ];

    wayland.windowManager.hyprland.settings.config.general = {
        layout = "scrolling";
    };
}
