{
    description = "Epic multi-system modular Nix conf!";

    inputs = {
        nixpkgs.url = "nixpkgs/nixos-unstable";
        home-manager = {
            url= "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        umbriel.url = "github:noctalia-dev/umbriel";
    };

    outputs = { nixpkgs, home-manager, umbriel, ... }@inputs:

    let
        username = "wm";
    in

    {
        # Declaration for FW13
        nixosConfigurations.fw13 = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = {
                inherit username;
                inherit inputs;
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
                            inherit inputs;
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
        # Declaration for nixsauce (desktop)
        nixosConfigurations.nixsauce = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = {
                inherit username;
                inherit inputs;
            };
            modules = [
                ./hosts/nixsauce
                home-manager.nixosModules.home-manager {
                    home-manager = {
                        useGlobalPkgs = true;
                        useUserPackages = true;

                        users.${username} = import ./home/hosts/nixsauce;

                        extraSpecialArgs = {
                            inherit username;
                            inherit inputs;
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
