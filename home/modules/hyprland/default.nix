{ lib, nixosConfig, pkgs, ... }:

{
    imports = [
        ./common/prettiness.nix
        ./common/input.nix
        ./common/binds.nix
        ./common/wallpaper.nix
        ./common/windowrules.nix
        ./common/workspaces.nix
        ./common/layouts
    ] ++ lib.optionals nixosConfig.isLaptop [
        ./laptopDefault.nix
    ];

    # As per home-manager wiki, this only enables home-manager config for hyprland
    # it is still required to have programs.hyprland.enable = true in NixOS config
    wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        package = null;
        portalPackage = null;
        settings.config.misc.disable_hyprland_logo = true;
        settings.config.misc.disable_splash_rendering = true;
    };

    home.packages = with pkgs; [hyprpaper];

}
