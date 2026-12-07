{
    config,
    myHost,
    pkgs,
    ...
}:

let
    style = myHost.style;

    color =
        name:
        let
            paletteName = style.colors.${name} or name;
        in
        "#${config.lib.stylix.colors.${paletteName}}";

    theme = pkgs.writeText "custom.rasi" ''
        * {
          background: ${color "surface"};
          foreground: ${color "foreground"};
          selected: ${color "primary"};
          active: ${color "secondary"};
          urgent: ${color "warning"};
        }

        window {
          width: 60%;
          border: 2px;
          border-color: ${color "separator"};
          border-radius: 5px;
          background-color: @background;
        }

        entry {
            background-color: @background;
            text-color: @foreground;
            placeholder-color: @foreground;
            border: 0px;
            padding: 0px;
        }

        inputbar {
            background-color: @background;
            text-color: @foreground;
            padding: 6px;
            border-radius: 3px;
            children: [ prompt, entry ];
            spacing: 5px;
        }

        prompt {
            background-color: @background;
            text-color: @foreground;
        }

        mainbox {
          background-color: @background;
          children: [ inputbar, listview ];
          spacing: 6px;
          padding: 10px;
        }

        listview {
          background-color: @background;
          lines: 10;
          spacing: 2px;
        }

        element {
          background-color: @background;
          text-color: @foreground;
          padding: 8px;
          border-radius: 3px;
        }

        element selected {
          background-color: @selected;
          text-color: @background;
        }

        element-text {
          background-color: inherit;
          text-color: inherit;
        }

        element-icon {
          background-color: inherit;
          size: 24px;
          margin: 0 10px 0 0;
        }

        scrollbar {
          background-color: @background;
          handle-color: @selected;
        }
    '';
in
{
    programs.rofi = {
        enable = true;

        plugins = with pkgs; [
            rofi-calc
        ];

        modes = [
            "drun"
            "run"
            "window"
            "ssh"
            "calc"
        ];

        terminal = "alacritty";

        extraConfig = {
            show-icons = true;
            display-drun = "Apps";
            case-sensitive = false;
        };
    };

    xdg.configFile."rofi/config.rasi".text = ''
        configuration {
          case-sensitive: false;
          display-drun: "Apps";
          modes: [ "drun", "run", "window", "ssh", "calc" ];
          show-icons: true;
          terminal: "alacritty";
        }

        @theme "custom"
    '';
    xdg.configFile."rofi/themes/custom.rasi".source = theme;
}
