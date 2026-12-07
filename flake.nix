{
    description = "My NixOS dotfiles";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        home-manager = {
            url = "github:nix-community/home-manager";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        stylix.url = "github:danth/stylix";
        zen-browser.url = "github:youwen5/zen-browser-flake";
        nixvim.url = "github:nix-community/nixvim";
    };

    outputs =
        {
            nixpkgs,
            home-manager,
            stylix,
            ...
        }@inputs:

        let
            lib = nixpkgs.lib;
            myLib = import ./lib { inherit lib; };

            hosts = lib.filter (
                host:
                builtins.pathExists ./hosts/${host}/host.nix
                && builtins.pathExists ./hosts/${host}/hardware-configuration.nix
            ) (builtins.attrNames (builtins.readDir ./hosts));

            mkHost =
                hostName:

                let
                    host = import ./hosts/${hostName}/host.nix;

                    myHost = lib.foldl' lib.recursiveUpdate { } ((map import host.settings) ++ [ host ]);

                in

                lib.nixosSystem {

                    system = myHost.machine.system;

                    specialArgs = {
                        inherit myHost inputs myLib;
                    };

                    modules = [

                        ./hosts/${hostName}/hardware-configuration.nix
                        #./hosts/${hostName}/configuration.nix

                        ./modules/system/default.nix
                        ./modules/hardware/default.nix
                        ./modules/os/default.nix

                        stylix.nixosModules.stylix
                    ]
                    ++ lib.optional (builtins.pathExists ./hosts/${hostName}/disks.nix) ./hosts/${hostName}/disks.nix
                    ++ [

                        home-manager.nixosModules.home-manager

                        {

                            networking.hostName = myHost.machine.hostname;

                            home-manager = {

                                useUserPackages = true;

                                extraSpecialArgs = {
                                    inherit myHost inputs myLib;
                                };

                                users.${myHost.machine.username} = {
                                    home.stateVersion = myHost.machine.homeVersion;
                                    imports = [
                                        #./hosts/${hostName}/home.nix
                                        ./modules/home/default.nix
                                        inputs.nixvim.homeModules.nixvim
                                    ];
                                    nixpkgs = {
                                        config.allowUnfree = myHost.machine.unfreePkgs;
                                    };
                                };

                                sharedModules = [
                                    stylix.homeModules.stylix
                                ];
                            };
                        }
                    ];
                };

        in
        {

            nixosConfigurations = lib.genAttrs hosts mkHost;

        };
}
