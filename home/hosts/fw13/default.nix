{ lib, nixosConfig, username, ... }:

{
    imports = [
        ../../modules/common.nix

        #########################
        ### INSTALLED MODULES ###
        #########################

        ../../modules/jdk/25.nix
        ../../modules/netUtils.nix
        ../../modules/fastfetch.nix

        # Only applies hyprland config if enabled in host config
    ] ++ lib.optionals nixosConfig.programs.hyprland.enable [
        ../../modules/hyprland/hosts/fw13
    ];

    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "26.05";
}
