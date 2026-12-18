{ lib, nixosConfig, pkgs, ... }:

{
    imports = [
        ./git.nix
        ./vim
        ./alacritty.nix
        ./bash
        ./cursor.nix
        ./readline.nix
        ./fastfetch.nix
        ./fuzzel.nix
    ] ++ lib.optionals nixosConfig.isLaptop [
        ./laptop.nix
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
