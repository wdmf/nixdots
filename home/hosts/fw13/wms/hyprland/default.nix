{ ... }:
{
    _module.args.monitors = {
        main = "eDP-1";
    };
    imports = [
        ../../../../modules/hyprland
        ./input.nix
        ./displays.nix
    ];
}
