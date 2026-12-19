{ inputs, config, pkgs, username, ... }:

{
    imports =
        [
            ./hardware-configuration.nix
            ../../modules/common.nix
            ../../modules/steam.nix
            inputs.umbriel.nixosModules.default
        ];

        programs.umbriel.enable = false;
        programs.hyprland.enable = true;

        isLaptop = false;

        boot.kernelPackages = pkgs.linuxPackages_latest;

        networking.hostName = "nixsauce";

        users.users."${username}" = {
            isNormalUser = true;
            extraGroups = [ "networkmanager" "wheel" ];
        };

        # NVIDIA config
        hardware.graphics.enable = true;
        # Proprietary NVIDIA kernel module
        services.xserver.videoDrivers = [ "nvidia" ];
        # Use open source driver
        hardware.nvidia.open = true;

# This value determines the NixOS release from which the default
# settings for stateful data, like file locations and database versions
# on your system were taken. It‘s perfectly fine and recommended to leave
# this value at the release version of the first install of this system.
# Before changing this value read the documentation for this option
# (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
# The same applies to home.stateVersion in ./home/hosts/[...] config.
system.stateVersion = "27.05";

}
