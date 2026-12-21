{ lib, pkgs, ... }:

{
    imports = [
        ./boot
        ./shell
    ];

    config = {
        # Use latest stable kernel in tracked nixpkgs.
        boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

        # Default WM
        programs.hyprland.enable = lib.mkDefault true;

        networking.networkmanager.enable = true;
        time.timeZone = "America/Toronto";
        nixpkgs.config.allowUnfree = true;
        nix.settings.experimental-features = [ "nix-command" "flakes" ];
    };

    options = {
        isLaptop = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = "System is laptop?";
        };
    };
}
