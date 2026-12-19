{ config, ... }:

{
    services.hyprpaper = {
        enable = true;

        settings = {
            wallpaper = [
                {
                    monitor = "";
                    path = "${config.home.homeDirectory}/wallpapers/default.jpg";
                }
            ];
            splash = false;
        };
    };
}
