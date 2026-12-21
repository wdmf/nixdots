{ lib, ... }:

{
    options.displays.primary = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Logical primary display";
    };
}
