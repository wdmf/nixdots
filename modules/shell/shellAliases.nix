{ ... }:
{
    environment.shellAliases = {
        # Removes default NixOS aliases which are
        # set by the shells-environment module.
        l = null;
        ll = null;
        ls = null;
    };
}
