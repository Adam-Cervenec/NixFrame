{ pkgs, ... }:

{
    home.packages = with pkgs; [
        umu-launcher
        winetricks
        unzip
        p7zip
        cabextract
    ];

    programs.mangohud.enable = true;
}
