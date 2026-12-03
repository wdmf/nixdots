{ lib, nixosConfig, pkgs, ... }:

{
    imports = [
        ./git.nix
        ./vim
        ./alacritty.nix
        ./bash
        ./shellAliases.nix
        ./cursor.nix
        ./readline.nix
    ] ++ lib.optionals nixosConfig.isLaptop [
        ./laptopDefault
    ];

    home.packages = with pkgs; [
        wget
        firefox
        eza
        p7zip
        traceroute

        # Fonts
        nerd-fonts.jetbrains-mono
    ];
}
