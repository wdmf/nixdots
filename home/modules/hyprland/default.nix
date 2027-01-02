{ lib, nixosConfig, pkgs, ... }:

# This config file is only ever enabled if:
# Host system config has programs.hyprland.enable = true; set.
# Home system config should then check whether above is true,
# and import this file.

{
    imports = [
        ./prettiness.nix
        ./input.nix
        ./binds
        ./wallpaper.nix
        ./windowrules.nix
        ./layouts
        ./workspaces.nix
        ./mainland.nix
        ./autostart.nix
        ./displays.nix
    ] ++ lib.optionals nixosConfig.isLaptop [
        ./laptop.nix
    ];

    # As per home-manager wiki, this only enables home-manager config for hyprland
    # it is still required to have programs.hyprland.enable = true in NixOS config
    wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";

        # Set to null in order to use NixOS system-defined package
        package = null;
        portalPackage = null;

        # Disable splashtext & default wallpapers
        settings.config.misc.disable_hyprland_logo = true;
        settings.config.misc.disable_splash_rendering = true;

        settings.config.ecosystem.no_donation_nag = true;
        settings.config.ecosystem.no_update_news = true;
    };

    home.packages = with pkgs; [hyprpaper];

}
