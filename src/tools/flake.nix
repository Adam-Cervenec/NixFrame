# For installer program:
#
# standard compilation:
# gcc -std=c11 -Wall -Wextra -pedantic -g installer.c -o build/nixframe-installer
# nix develop .#installer
#
#
#

{
    description = "Development environments for NixFrame tools";

    inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    outputs = { nixpkgs, ... }: {
        devShells = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
            system:
            let
                pkgs = nixpkgs.legacyPackages.${system};
            in
            {
                installer = pkgs.mkShell {
                    nativeBuildInputs = with pkgs; [
                        gcc
                        gnumake
                        valgrind
                    ];
                };
            }
        );
    };
}
