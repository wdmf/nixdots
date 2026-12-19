{ lib, nixosConfig, username, ... }:

{
    imports = [
        ../../modules/common

        # Only applies configs if enbled in host system config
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
