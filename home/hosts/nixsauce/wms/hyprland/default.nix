{ ... }:
{
    # Host-specific variables
    # Commenting here because I just learned about this
    _module.args.monitors = {
        main = "DP-1";
        right = "HDMI-A-1";
    };
    imports = [
        ../../../../modules/hyprland
        ./binds.nix
        ./displays.nix
        ./workspaces.nix
        ./windowrules.nix
        ./autostart.nix
    ];
}
