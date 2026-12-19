{ lib, nixosConfig, username, ... }:

{
    imports = [
        ../../modules/common

        ../../modules/jdk/25.nix

        # Only applies configs if enabled in host system config
    ] ++ lib.optionals nixosConfig.programs.hyprland.enable [
        ./wms/hyprland
    ] ++ lib.optionals nixosConfig.programs.umbriel.enable [
        ./wms/umbriel
    ];

    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    home.stateVersion = "26.05";
}
