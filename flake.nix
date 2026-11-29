{
    description = "Epic multi-system modular Nix conf!";

    inputs = {
        nixpkgs.url = "nixpkgs/nixos-unstable";
        home-manager = {
            url= "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    outputs = { nixpkgs, home-manager, ... }:

    let
        username = "wm";
    in

        # Declaration for FW13
    {
        nixosConfigurations.nixsauce = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = {
                inherit username;
            };
            modules = [
                ./hosts/fw13
                home-manager.nixosModules.home-manager {
                    home-manager = {
                        useGlobalPkgs = true;
                        useUserPackages = true;

                        users.${username} = import ./home/hosts/fw13;

                        extraSpecialArgs = {
                            inherit username;
                        };

                        # When home manager overwrites an existing
                        # hard-written file, copy the old one into
                        # fileName.bak
                        backupFileExtension = "bak";
                    };
                }
            ];
        };
        # Other config here:
    };

}
