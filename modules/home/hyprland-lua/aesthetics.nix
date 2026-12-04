{
    myHost,
    config,
    lib,
    ...
}:

let
    style = myHost.style;
in
{
    wayland.windowManager.hyprland.settings.config = {

        general = {
            gaps_in = style.gaps / 2;
            gaps_out = style.gaps;
            border_size = style.border.width.bold;
        };

        decoration = {
            rounding = style.border.roundness.window;

            shadow = {
                enabled = style.shadow.enable or true;
                range = 20;
                render_power = 3;
            };

            blur = {
                enabled = style.blur.enable or true;
                size = 4;
                passes = 3;
                vibrancy = 0.1696;
            };

            active_opacity = style.opacity.window.active;
            inactive_opacity = style.opacity.window.inactive;
        };

    };
    wayland.windowManager.hyprland.settings.config.group.groupbar = {
        enabled = true;
        font_size = 16;

        height = 20;
        indicator_height = 3;

        gaps_in = style.gaps;
        gaps_out = style.gaps;

        rounding = style.border.roundness.window;
        render_titles = true;
        gradients = true;
    };
}
