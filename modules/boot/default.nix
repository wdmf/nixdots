{ pkgs, ... }:

{
    imports = [
        ./systemd-boot.nix
        ./refind.nix
    ];
    environment.systemPackages = with pkgs; [
        efibootmgr
    ];
}
