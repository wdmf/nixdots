{ pkgs, ... }:

{
    home.pointerCursor = {
        enable = true;
        package = pkgs.capitaine-cursors;
        name = "capitaine-cursors";
        size = 28;
        gtk.enable = true;
        x11.enable = true;
        x11.size = 28;
    };
    # Enables GTK theming
    gtk.enable = true;
}
