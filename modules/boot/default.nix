{ pkgs, ... }:

{
    imports = [
        ./systemd-boot.nix
    ];
    environment.systemPackages = with pkgs; [
        efibootmgr
    ];
}
