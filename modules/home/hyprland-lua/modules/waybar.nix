{ config, myHost, ... }:

let
    monitors = myHost.hardware.waybar.monitors;
    style = myHost.style;
    #stylix = device.modules.stylix;

    color =
        name:
        let
            paletteName = style.colors.${name} or name;
        in
        "#${config.lib.stylix.colors.${paletteName}}";
in
{
    programs.waybar = {
        enable = true;

        settings = {

            mainBar = {
                layer = "top";
                position = "top";
                margin-top = 0;
                height = 40;
                output = monitors;

                modules-left = [
                    "cpu"
                    "memory"
                    "disk"
                    "hyprland/submap"
                    "custom/layout"
                ];
                modules-center = [ "hyprland/workspaces" ];
                modules-right = [
                    "tray"
                    "battery"
                    "backlight"
                    "power-profiles-daemon"
                    "network"
                    "wireplumber#sink"
                    "wireplumber#source"
                    "hyprland/language"
                    "clock"
                ];

                "hyprland/workspaces" = {
                    format = "{name}";

                    persistent-workspaces = {
                        "*" = [
                            1
                            2
                            3
                            4
                            5
                            6
                            7
                            8
                            9
                            10
                        ];
                    };
                };

                "hyprland/language" = {
                    format = "{short}";
                };

                "hyprland/submap" = {
                    format = " {}";
                    max-length = 12;
                    tooltip = false;
                    always-on = true;
                };

                "battery" = {
                    bat = "BAT1";
                    interval = 1;

                    format = "{capacity}% {icon} {power:.0f} W";

                    states = {
                        warning = 25;
                        critical = 10;
                    };

                    format-icons = {
                        default = [
                            "󰂎"
                            "󰁺"
                            "󰁻"
                            "󰁼"
                            "󰁽"
                            "󰁾"
                            "󰁿"
                            "󰂀"
                            "󰂁"
                            "󰂂"
                            "󰁹"
                        ];
                        charging = [
                            "󰢟"
                            "󰢜"
                            "󰂆"
                            "󰂇"
                            "󰂈"
                            "󰢝"
                            "󰂉"
                            "󰢞"
                            "󰂊"
                            "󰂋"
                            "󰂅"
                        ];
                    };
                };
                "backlight" = {
                    device = "intel_backlight";
                    format = "{percent}% {icon}";
                    scroll-step = 5.0;
                    min-brightness = 5.0;
                    format-icons = [
                        " "
                        " "
                    ];
                };
                "custom/layout" = {
                    exec = ''
                        hyprctl getoption general:layout | sed -n 's/^str: //p'
                    '';
                    interval = 2;
                    format = "󰕰 {}";
                    tooltip = false;
                };

                "power-profiles-daemon" = {
                    format = "{icon}";
                    tooltip = true;
                    tooltip-format = ''
                        Power profile: {profile}
                        Driver: {driver}
                    '';

                    format-icons = {
                        default = "";
                        performance = "";
                        balanced = "";
                        power-saver = "";
                    };
                };

                "clock" = {
                    interval = 1;
                    tooltip = false;

                    format = "󰃰 {:%d.%m. %H:%M}";
                };

                "network" = {
                    #interface = ; # todo dedalat a vymyslet

                    format = "{ifname}";
                    format-wifi = "{essid} ({signalStrength}%) ";
                    format-ethernet = "{ifname} ";
                    format-disconnected = "";

                    tooltip-format = "{ifname}";
                    tooltip-format-wifi = "{essid} ({signalStrength}%) ";
                    tooltip-format-ethernet = "{ifname} ";
                    tooltip-format-disconnected = "Disconnected";

                    max-length = 50;

                    on-click = "nm-connection-editor";
                };

                "wireplumber#sink" = {
                    format = "{volume}% {icon}";
                    format-muted = "󰖁";
                    format-icons = [
                        ""
                        ""
                        ""
                    ];

                    on-click = "hyprpwcenter";
                    on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";

                    scroll-step = 5;

                    states = {
                        low = 0;
                    };
                };

                "wireplumber#source" = {
                    node-type = "Audio/Source";

                    format = "{volume}% ";
                    format-muted = "";

                    on-click = "hyprpwcenter";
                    on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";

                    scroll-step = 5;
                };

                "memory" = {
                    interval = 10;
                    format = "  {used:0.1f}/{total:0.1f}G";
                    max-length = 12;

                    states = {
                        warning = 70;
                        critical = 90;
                    };
                };

                "disk" = {
                    interval = 30;
                    format = "  {used}";

                    states = {
                        warning = 70;
                        critical = 90;
                    };
                };

                "cpu" = {
                    interval = 1;
                    format = "  {icon0}{icon1}{icon2}{icon3} {usage:>2}%";
                    format-icons = [
                        "▁"
                        "▂"
                        "▃"
                        "▄"
                        "▅"
                        "▆"
                        "▇"
                        "█"
                    ];

                    states = {
                        warning = 70;
                        critical = 90;
                    };
                };

            };
        };

        style = ''
            * {
                border: none;
                border-radius: 0;
                font-size: ${builtins.toString style.fonts.size.waybar}px;
                font-weight: 500;
                min-height: 0;
                margin: 0;
                padding: 0;
            }

            window#waybar {
                background: ${color "surface"};
                color: ${color "foreground"};
            }

            /* ========================================
               MODULE GROUPS
               ======================================== */

            .modules-left,
            .modules-center,
            .modules-right {
                padding: 0 8px;
            }

            /* ========================================
               LEFT: SYSTEM MONITORING
               ======================================== */

            #cpu,
            #memory,
            #disk {
                background: transparent;
                color: ${color "foreground"};
                padding: 0 7px;
                margin: 0;
            }

            #cpu {
                color: ${color "foreground"};
            }

            #memory {
                color: ${color "foreground"};
            }

            #disk {
                color: ${color "foreground"};
            }

            #submap {
                color: ${color "foreground"};
                font-weight: 700;
                padding: 0 10px;
                margin-left: 8px;
                border-left: 1px solid ${color "separator"};
            }

            /* ========================================
               CENTER: WORKSPACES
               ======================================== */

            #workspaces {
                background: transparent;
                margin: 0 8px;
            }

            #workspaces button {
                background: transparent;
                color: ${color "base04"};
                padding: 0 9px;
                margin: 6px 2px;
                border-radius: 6px;
                font-weight: 500;
                transition: all 200ms ease-in-out;
            }

            #workspaces button:hover {
                background: ${color "base02"};
                color: ${color "foreground"};
            }

            #workspaces button.active {
                background: ${color "secondary"};
                color: ${color "surface"};
                font-weight: 900;
                padding: 0 14px;
                border-radius: 6px;
            }

            #workspaces button.urgent {
                background: ${color "warning"};
                color: ${color "surface"};
            }

            /* ========================================
               RIGHT: SYSTEM STATUS
               ======================================== */

            #tray,
            #battery,
            #power-profiles-daemon,
            #network,
            #wireplumber,
            #language,
            #backlight,
            #clock {
                background: transparent;
                color: ${color "foreground"};
                padding: 0 8px;
                margin: 0;
            }

            /* Battery and power */

            #battery {
                color: ${color "foreground"};
                padding-left: 10px;
            }

            #power-profiles-daemon {
                color: ${color "foreground"};
            }

            #power-profiles-daemon.power-saver {
                color: ${color "foreground"};
            }

            #power-profiles-daemon.balanced {
                color: ${color "primary"};
            }

            #power-profiles-daemon.performance {
                color: ${color "special"};
            }

            /* Network and audio */

            #network {
                padding-left: 12px;
                margin-left: 5px;
                border-left: 1px solid ${color "separator"};
            }

            #wireplumber {
                color: ${color "foreground"};
            }

            #network:hover,
            #wireplumber:hover {
                color: ${color "foreground"};
            }

            /* Language and clock */

            #language {
                color: ${color "foreground"};
                padding-left: 12px;
                margin-left: 5px;
                border-left: 1px solid ${color "separator"};
            }

            #clock {
                color: ${color "foreground"};
                font-weight: 700;
                padding-left: 10px;
            }

            /* ========================================
               WARNINGS
               ======================================== */

            #battery.warning,
            #cpu.warning,
            #memory.warning,
            #disk.warning {
                color: ${color "secondary"};
            }

            #network.disconnected,
            #wireplumber.muted,
            #battery.critical,
            #cpu.critical,
            #memory.critical,
            #disk.critical {
                color: ${color "warning"};
            }

            /* ========================================
               TOOLTIP
               ======================================== */

            tooltip {
                background: ${color "surface"};
                color: ${color "foreground"};
                border: 1px solid ${color "separator"};
                border-radius: 8px;
                padding: 6px;
            }
        '';
    };
}
