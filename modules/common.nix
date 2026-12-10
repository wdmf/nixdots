{ inputs, lib, ... }:

{
    imports = [
        ./boot
        ./shell
    ];

    config = {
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
