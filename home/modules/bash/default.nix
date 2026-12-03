{ ... }:

{
    imports = [
        ./aliases.nix
    ];
    programs.bash = {
        enable = true;
        shellOptions = [
            "cdspell"
            "autocd"
            "dirspell"
        ];
        initExtra = ''
            PS1="\[\e[38;5;29;1;3m\](\[\e[38;5;29m\]\u\[\e[38;5;29m\])\[\e[0m\] \[\e[38;5;139;1m\]>>\[\e[0m\] \[\e[38;5;104;1;3m\](\[\e[38;5;104m\]\w\[\e[38;5;104m\]/\[\e[38;5;104m\])\[\e[23;38;5;139m\]\$\[\e[0m\] "
        '';
    };
}
