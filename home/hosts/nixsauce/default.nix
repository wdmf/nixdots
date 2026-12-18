{ lib, nixosConfig, username, ... }:

{
    imports = [
        ../../modules/common.nix

        #########################
        ### INSTALLED MODULES ###
        #########################

        ../../modules/fastfetch.nix

        # Only applies umbriel config if enabled in host config
    ] ++ lib.optionals nixosConfig.programs.umbriel.enable [
        ./wms/umbriel
    ];

    programs.discord.enable = true;

    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "27.05";
}
