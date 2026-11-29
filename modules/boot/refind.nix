{ pkgs, config, lib, ... }:

let
    esp = config.boot.loader.efi.efiSysMountPoint;

    refindConfig = pkgs.writeText "refind.conf" ''
        timeout 5
        scanfor manual,internal,external

        default_selection "NixOS (systemd-boot)"

        menuentry "NixOS (systemd-boot)" {
            loader \EFI\systemd\systemd-bootx64.efi
        }
    '';
in
{
    boot.loader.systemd-boot = {
        extraFiles = {
            "EFI/refind/BOOTX64.EFI" =
                "${pkgs.refind}/share/refind/refind_x64.efi";

            "EFI/refind/refind.conf" =
                refindConfig;
        };

        extraInstallCommands = ''
            efi="${pkgs.efibootmgr}/bin/efibootmgr"

            # Find the physical disk and partition containing the ESP
            device="$(${pkgs.util-linux}/bin/findmnt -n -o SOURCE --mountpoint ${lib.escapeShellArg esp})"
            device="$(${pkgs.coreutils}/bin/readlink -f "$device")"

            disk="/dev/$(${pkgs.util-linux}/bin/lsblk -dn -o PKNAME "$device")"
            part="$(${pkgs.util-linux}/bin/lsblk -dn -o PARTN "$device")"
            uuid="$(${pkgs.util-linux}/bin/lsblk -dn -o PARTUUID "$device")"

            if [ -z "$uuid" ] || [ -z "$part" ] || [ "$disk" = "/dev/" ]; then
                echo "Could not identify the EFI System Partition" >&2
                exit 1
            fi

            # Check whether rEFInd is already registered on this ESP
            existing="$("$efi" -v |
                ${pkgs.gnugrep}/bin/grep -iF "$uuid" |
                ${pkgs.gnugrep}/bin/grep -iF '\EFI\refind\BOOTX64.EFI' || true)"

            if [ -z "$existing" ]; then
                echo "Registering rEFInd with UEFI firmware..."

                "$efi" -C \
                    -d "$disk" \
                    -p "$part" \
                    -L "rEFInd" \
                    -l '\EFI\refind\BOOTX64.EFI'
            fi

            # Obtain the firmware-assigned entry number
            bootnum="$("$efi" -v |
                ${pkgs.gnugrep}/bin/grep -iF "$uuid" |
                ${pkgs.gnugrep}/bin/grep -iF '\EFI\refind\BOOTX64.EFI' |
                ${pkgs.gnused}/bin/sed -nE 's/^Boot([[:xdigit:]]{4}).*/\1/p' |
                ${pkgs.coreutils}/bin/head -n 1)"

            if [ -z "$bootnum" ]; then
                echo "Could not locate the rEFInd firmware entry" >&2
                exit 1
            fi

            # Ensure rEFInd is active
            if ! "$efi" | ${pkgs.gnugrep}/bin/grep -qE "^Boot$bootnum[*]"; then
                echo "Activating rEFInd entry Boot$bootnum"
                "$efi" -b "$bootnum" -a
            fi

            # Preserve existing boot order, but put rEFInd first
            current_order="$("$efi" |
                ${pkgs.gnused}/bin/sed -n 's/^BootOrder: //p')"

            if [ -z "$current_order" ]; then
                echo "Could not read UEFI BootOrder" >&2
                exit 1
            fi

            new_order="$bootnum"

            for entry in $(${pkgs.coreutils}/bin/echo "$current_order" |
                ${pkgs.coreutils}/bin/tr ',' ' '); do

                if [ "''${entry^^}" != "''${bootnum^^}" ]; then
                    new_order="$new_order,$entry"
                fi
            done

            if [ "$new_order" != "$current_order" ]; then
                echo "Setting rEFInd as the default UEFI boot manager..."
                "$efi" -o "$new_order"
            fi

            # Find and disable active Windows Boot Manager entries
            windows_ids="$(
                "$efi" -v |
                ${pkgs.gnugrep}/bin/grep -iF '\EFI\Microsoft\Boot\bootmgfw.efi' |
                ${pkgs.gnused}/bin/sed -nE 's/^Boot([[:xdigit:]]{4})\*.*/\1/p' ||
                true
            )"

            for id in $windows_ids; do
                echo "Disabling Windows Boot Manager entry Boot$id"
                "$efi" -b "$id" -A
            done
        '';
    };
}
