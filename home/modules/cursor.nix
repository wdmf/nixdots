{ pkgs, ... }:

{
    home.pointerCursor = {
        enable = true;
        package = pkgs.capitaine-cursors;
        name = "capitaine-cursors";
        size = 32;
        gtk.enable = true;
        x11.enable = true;
        x11.size = 32;
    };
    # Enables GTK theming
    gtk.enable = true;
}
