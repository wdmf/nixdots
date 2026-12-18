{ ... }:

{
    programs.alacritty = {
        enable = true;
        settings = {
            font = {
                size = 12;
                normal = {
                    family = "JetBrainsMono NF";
                    style = "Regular";
                };
                bold = {
                    family = "JetBrainsMono NF";
                    style = "ExtraBold";
                };
                italic = {
                    family = "JetBrainsMono NF";
                    style = "Italic";
                };
                bold_italic = {
                    family = "JetBrainsMono NF";
                    style = "ExtraBold Italic";
                };
            };
            window = {
                opacity = 0.85;
                padding = {x = 8; y = 8;};
            };
        };
    };
}
