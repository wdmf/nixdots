{ ... }:
{
    imports = [
        ../../../../modules/umbriel
        ./windowrules.nix
        ./workspaces.nix
        ./autostart.nix
        ./binds.nix
        ./displays.nix
    ];

    programs.umbriel.settings = {

    };
}
