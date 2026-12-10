{ lib, nixosConfig, pkgs, ... }:

{
    imports = [
        ./git.nix
        ./vim
        ./alacritty.nix
        ./bash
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
        kitty

        # Fonts
        nerd-fonts.jetbrains-mono
    ];
}
