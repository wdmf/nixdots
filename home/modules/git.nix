{ username, ... }:

{
    programs.git = {
        enable = true;
        settings.user = {
            name = "${username}";
            email = "81058389+wdmf@users.noreply.github.com";
            init.defaultBranch = "main";
        };
    };
}
