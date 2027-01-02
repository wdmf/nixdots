{ osConfig, ... }: {
    programs.bash.shellAliases = {
        # The following section is a little much, but I'm keeping
        # it in both for reference, and to show (myself, I guess?)
        # that I'm actually learning something... right?

        # This crazy-looking string prints every path in $PATH,
        # separated by newlines.
        # awk substitues ':'with '\n'
        #path = "echo $PATH | awk '{gsub(/:/, \"\\n\"); print}'";

        # Similarly, the same can be accompleshed using sed,
        # with a more familiar syntax; reminds me of vi.
        #path = "echo $PATH | sed 's/:/\\n/g'";

        # tr accomplishes this same behaviour, as it simply
        # replaces individual characters with another.
        #path = "echo $PATH | tr ':' '\\n'";

        # This same behaviour can also be accomplished using
        # awk's built-in field-separator & a for loop.
        # NF represents the (N)umber of (F)ields for the current
        # record read by awk.
        path = "echo $PATH | awk -F: '{for (i=1; i<=NF; i++) print $i}'";
        # Leaving this last one enabled as it seemed the most
        # "right" to me. Though, my favourite one is probably
        # the sed one, due to my familiarity with the syntax.
        # Perhaps one day I'll have a revelation and
        # change my mind.

        # The "--no-quotes" argument prevents quotes from being
        # drawn around names containing spaces.

        # List/list all, truncating symlinks to "filename@",
        # indicating mountpoints, and indicating time based
        # on last metadata change.
        ls = "eza -lXMF --group-directories-first --changed --no-quotes";
        la = "eza -lAXMF --group-directories-first --changed --no-quotes";
        # List all, expanding symlinks.
        ll = "eza -lAMF --group-directories-first --changed --no-quotes";

        # Tree/tree all, truncating symlinks to "filename@",
        # indicating mountpoints, going 3 levels deep.
        tree = "eza -TXMF --level=3 --group-directories-first --no-quotes";
        trall = "eza -TAXMF --level=3 --group-directories-first --no-quotes";
        # Same but no depth limit.
        treep = "eza -TXMF --group-directories-first --no-quotes";
        trallp = "eza -TAXMF --group-directories-first --no-quotes";

        # This alias is so that sudo properly reads from bashrc.
        # Not really sure why/how this works. Thanks reddit!
        # UPDATE: Did some more reading, apparently, having
        # the extra space will cause bash to expand aliases in arguments.
        sudo = "sudo ";

        grep = "grep --color=auto";
        ff = "fastfetch";

        # Nix
        nsp = "nix-shell -p";
        nrs = "nixos-rebuild switch --flake .#${osConfig.networking.hostName}";
        nrt = "nixos-rebuild test --flake .#${osConfig.networking.hostName}";
        nrb = "nixos-rebuild boot --flake .#${osConfig.networking.hostName}";
        nso = "nix-store --optimise -v";
        ncd = "nix-collect-garbage -d";

        # Who doesn't make typos?
        vmi = "vim";
        gerp = "grep";
        dc = "cd";
    };
}
