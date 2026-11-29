{ ... }:

{
    boot.loader = {
        efi.canTouchEfiVariables = true;

        systemd-boot = {
            enable = true;
            configurationLimit = 10;
            editor = false;
        };
        timeout = 3;
    };
}
