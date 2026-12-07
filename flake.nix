{
    description = "NixFrame";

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
            nixDir = ./src/nix;
            hostsDir = nixDir + "/hosts";
            modulesDir = nixDir + "/modules";

            lib = nixpkgs.lib;
            myLib = import (nixDir + "/lib") { inherit lib; };

            hosts = lib.filter (
                host:
                builtins.pathExists (hostsDir + "/${host}/host.nix")
                && builtins.pathExists (hostsDir + "/${host}/hardware-configuration.nix")
            ) (builtins.attrNames (builtins.readDir hostsDir));

            mkHost =
                hostName:

                let
                    hostDir = hostsDir + "/${hostName}";
                    disksPath = hostDir + "/disks.nix";
                    host = import (hostDir + "/host.nix");

                    myHost = lib.foldl' lib.recursiveUpdate { } ((map import host.settings) ++ [ host ]);

                in

                lib.nixosSystem {

                    system = myHost.machine.system;

                    specialArgs = {
                        inherit myHost inputs myLib;
                    };

                    modules = [

                        (hostDir + "/hardware-configuration.nix")
                        #(hostDir + "/configuration.nix")

                        (modulesDir + "/system/default.nix")
                        (modulesDir + "/hardware/default.nix")
                        (modulesDir + "/os/default.nix")

                        stylix.nixosModules.stylix
                    ]
                    ++ lib.optional (builtins.pathExists disksPath) disksPath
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
                                        #(hostDir + "/home.nix")
                                        (modulesDir + "/home/default.nix")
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
