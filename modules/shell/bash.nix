{ ... }:
{
    programs.bash.enable = true;

    # This line is required to overwrite the default /etc/inputrc
    # pulled by the nix bash module.

    # Can be overridden either with '.text'
    # for a line-by-line config
    # or using '.source' for a source inputrc file.
    environment.etc."inputrc".text = "";
}
