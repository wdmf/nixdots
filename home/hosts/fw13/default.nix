{ lib, nixosConfig, username, ... }:

{
    imports = [
        ../../modules/common

        #########################
        ### INSTALLED MODULES ###
        #########################

        ../../modules/jdk/25.nix

        # Only applies hyprland config if enabled in host config
    ] ++ lib.optionals nixosConfig.programs.hyprland.enable [
        ../../modules/hyprland/hosts/fw13
    ] ++ lib.optionals nixosConfig.programs.umbriel.enable [
        ./wms/umbriel
    ];

    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "26.05";
}
