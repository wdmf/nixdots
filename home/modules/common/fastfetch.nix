{ nixosConfig, ... }:
let
    # These are the same colours I use for my PS1.
    # I should look into a way to globalize this color scheme.
    green = "#00875f";
    magenta = "#af87af";
    lavender = "#8787d7";
in
{
    programs.fastfetch = {
        enable = true;

        settings = {
            logo = {
                source = "none";
            };
            display = {
                separator = " ➜ ";
                color = {
                    separator = "bold_${magenta}";
                    output = "${lavender}";
                };
            };
            modules = [
                {
                    type = "battery";
                }
                {
                    type = "disk";
                }
                {
                    type = "memory";
                }
                {
                    type = "wm";
                }
                {
                    type = "cursor";
                }
                {
                    type = "display";
                }
                {
                    type = "shell";
                }
                {
                    type = "packages";
                }
                {
                    type = "uptime";
                }
                {
                    type = "bootmgr";
                }
                {
                    type = "os";
                }
                {
                    type = "cpu";
                }
                {
                    type = "poweradapter";
                }
                {
                    type = "custom";
                    format = "{#bold_${magenta}}┏━{#}{#bold_underline_${lavender}}NETWORKING{#}";
                }
                {
                    type = "localip";
                    key = "{#bold_${magenta}}┣━{#}{#bold_${green}}IPv4{#}";
                    format = "{ipv4}";
                }
                {
                    type = "localip";
                    showIpv4 = false;
                    showIpv6 = true;
                    key = "{#bold_${magenta}}┣━{#}{#bold_${green}}IPv6{#}";
                    format = "{ipv6}";
                }
                {
                    type = "localip";
                    showIpv4 = true;
                    showIpv6 = true;
                    showMac = true;
                    key = "{#bold_${magenta}}┣━━{#}{#bold_${green}}MAC{#}";
                    format = "{mac}";
                }
                {
                    type = "wifi";
                    key = "{#bold_${magenta}}┗━{#}{#bold_${green}}WiFi{#}";
                    format = "{?ssid}Connected: \"{ssid}\" over {protocol} using {security}{?}{/ssid}Disconnected{/}";
                }
            ];
        };
    };
}
