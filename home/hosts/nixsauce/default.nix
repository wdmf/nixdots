{ lib, nixosConfig, username, ... }:

{
    imports = [
        ../../modules/common

        #########################
        ### INSTALLED MODULES ###
        #########################


        # Only applies umbriel config if enabled in host config
    ] ++ lib.optionals nixosConfig.programs.umbriel.enable [
        ./wms/umbriel
    ] ++ lib.optionals nixosConfig.programs.hyprland.enable [
        ./wms/hyprland
    ];

    programs.discord.enable = true;
    xdg.configFile."discord/settings.json".enable = false;

    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "27.05";
}
