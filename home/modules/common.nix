{ lib, nixosConfig, pkgs, ... }:

{
    imports = [
        ./git.nix
        ./vim
        ./alacritty.nix
        ./bash.nix
        ./shellAliases.nix
        ./cursor.nix
        ./readline.nix
    ] ++ lib.optionals nixosConfig.isLaptop [
        ./laptopDefault
    ];

    home.packages = with pkgs; [
        wget
        firefox
        fastfetch
        eza
        p7zip
        traceroute
        inlyne # Probably move out of common later
               # Related bash alias!!!

        # Fonts
        nerd-fonts.jetbrains-mono
    ];
}
