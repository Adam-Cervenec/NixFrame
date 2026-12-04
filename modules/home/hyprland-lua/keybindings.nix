{ lib, myHost, ... }:

let
    mod = myHost.profile.hyprland.modKey;

    browser = myHost.profile.apps.default.browser;
    terminal = myHost.profile.apps.default.terminal;
    fileManager = myHost.profile.apps.default.fileManager;
    codeEditor = myHost.profile.apps.default.codeEditorCommand;
    notes = myHost.profile.apps.default.notes;

    inherit (lib) genList;

    # Lua helpers
    lua = lib.generators.mkLuaInline;

    exec = command: "hl.dsp.exec_cmd(${builtins.toJSON command})";

    luaFlags =
        flags:
        "{ "
        + lib.concatStringsSep ", " (
            lib.mapAttrsToList (name: value: "${name} = ${if value then "true" else "false"}") flags
        )
        + " }";

    # Scratchpad helper
    scratchpad =
        keys: name: command: width: height:
        bind keys ''
            function()
                local name = ${builtins.toJSON name}
                local target = "special:" .. name
                local workspace = hl.get_workspace(target)

                if workspace and #hl.get_workspace_windows(workspace) > 0 then
                    hl.dispatch(
                        hl.dsp.workspace.toggle_special(name)
                    )
                else
                    hl.dispatch(
                        hl.dsp.exec_cmd(
                            ${builtins.toJSON command},
                            {
                                workspace = target,
                                float = true,
                                center = true,
                                size = {
                                    "monitor_w*${toString width}",
                                    "monitor_h*${toString height}"
                                }
                            }
                        )
                    )
                end
            end
        '';

    cycleLayout = ''
        function()
            local layouts = {
                "scrolling",
                "dwindle",
                "master",
                "monocle",
            }

            local workspace = hl.get_active_special_workspace()
                or hl.get_active_workspace()

            if not workspace then
                hl.dispatch(hl.dsp.exec_cmd(
                    "notify-send 'Layout' 'Workspace nenalezen'"
                ))
                return
            end

            local current = workspace.tiled_layout
            local nextLayout = layouts[1]

            for i, layout in ipairs(layouts) do
                if layout == current then
                    nextLayout = layouts[(i % #layouts) + 1]
                    break
                end
            end

            local selector = tostring(workspace.name)

            hl.workspace_rule({
                workspace = selector,
                layout = nextLayout,
            })

            hl.dispatch(hl.dsp.exec_cmd(
                "notify-send 'Layout' '"
                .. tostring(current)
                .. " -> "
                .. nextLayout
                .. "'"
            ))
        end
    '';

    hideScratchpad = ''
        function()
            local workspace = hl.get_active_special_workspace()

            if workspace then
                local name = workspace.name:gsub("^special:", "")

                hl.dispatch(
                    hl.dsp.workspace.toggle_special(name)
                )
            end
        end
    '';

    # Every binding is generated through hl.bind(keys, dispatcher, flags).
    mkBind = keys: dispatcher: flags: {
        _args = [
            keys
            (lua dispatcher)
        ]
        ++ lib.optional (flags != { }) [
            (lua (luaFlags flags))
        ];
    };

    bind = keys: dispatcher: mkBind keys dispatcher { };

    bindRepeat =
        keys: dispatcher:
        mkBind keys dispatcher {
            repeating = true;
        };

    bindLocked =
        keys: dispatcher:
        mkBind keys dispatcher {
            locked = true;
        };

    bindLockedRepeat =
        keys: dispatcher:
        mkBind keys dispatcher {
            locked = true;
            repeating = true;
        };

    bindMouse =
        keys: dispatcher:
        mkBind keys dispatcher {
            mouse = true;
        };

    # Workspaces
    workspaceBinds = genList (
        i: bind "${mod} + code:${toString (i + 10)}" "hl.dsp.focus({ workspace = ${toString (i + 1)} })"
    ) 10;

    moveWorkspaceBinds = genList (
        i:
        bind "${mod} + SHIFT + code:${toString (i + 10)}" "hl.dsp.window.move({ workspace = ${toString (i + 1)} })"
    ) 10;

    # Resize windows
    resizeBinds = [
        (bindRepeat "${mod} + CTRL + H" "hl.dsp.window.resize({ x = -15, y = 0, relative = true })")

        (bindRepeat "${mod} + CTRL + L" "hl.dsp.window.resize({ x = 15, y = 0, relative = true })")

        (bindRepeat "${mod} + CTRL + K" "hl.dsp.window.resize({ x = 0, y = -15, relative = true })")

        (bindRepeat "${mod} + CTRL + J" "hl.dsp.window.resize({ x = 0, y = 15, relative = true })")
    ];

    # Mouse binds
    mouseBinds = [
        (bindMouse "${mod} + mouse:272" "hl.dsp.window.drag()")

        (bindMouse "${mod} + mouse:273" "hl.dsp.window.resize()")
    ];

    # Media controls
    mediaBinds = [
        (bindLocked "XF86AudioNext" (exec "playerctl next"))

        (bindLocked "XF86AudioPause" (exec "playerctl play-pause"))

        (bindLocked "XF86AudioPlay" (exec "playerctl play-pause"))

        (bindLocked "XF86AudioPrev" (exec "playerctl previous"))
    ];

    # Volume and brightness
    volumeBrightnessBinds = [
        (bindLockedRepeat "XF86AudioRaiseVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"))

        (bindLockedRepeat "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))

        (bindLocked "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))

        (bindLocked "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

        (bindLockedRepeat "XF86MonBrightnessUp" (exec "brightnessctl s 10%+"))

        (bindLockedRepeat "XF86MonBrightnessDown" (exec "brightnessctl s 10%-"))
    ];

    # Global bindings
    globalBinds = [
        # Terminal
        (bind "${mod} + RETURN" (exec "uwsm app -- ${terminal}"))

        # Operations
        # Gracefully close the active window
        (bind "${mod} + Q" "hl.dsp.window.close()")

        # Force-kill an unresponsive application
        (bind "${mod} + SHIFT + Q" "hl.dsp.window.kill()")

        (bind "${mod} + F" "hl.dsp.window.fullscreen({ action = \"toggle\" })")

        (bind "${mod} + SHIFT + F" "hl.dsp.window.float({ action = \"toggle\" })")

        (bind "${mod} + P" "hl.dsp.window.pseudo({ action = \"toggle\" })")

        #(bind "${mod} + SHIFT + R" "hl.dsp.reload_config()")

        # Submap definitions
        (bind "${mod} + V" "hl.dsp.submap(\"Volume\")")

        (bind "${mod} + A" "hl.dsp.submap(\"Apps\")")

        (bind "${mod} + S" "hl.dsp.submap(\"System\")")

        (bind "${mod} + R" "hl.dsp.submap(\"Rofi\")")

        (bind "${mod} + code:47" "hl.dsp.submap(\"Scratchpad\")")

        (bind "${mod} + code:48" "hl.dsp.submap(\"Groups\")")

        # Window focus
        (bind "${mod} + H" "hl.dsp.focus({ direction = \"l\" })")

        (bind "${mod} + L" "hl.dsp.focus({ direction = \"r\" })")

        (bind "${mod} + K" "hl.dsp.focus({ direction = \"u\" })")

        (bind "${mod} + J" "hl.dsp.focus({ direction = \"d\" })")

        # Move windows
        (bind "${mod} + SHIFT + H" "hl.dsp.window.move({ direction = \"l\" })")

        (bind "${mod} + SHIFT + L" "hl.dsp.window.move({ direction = \"r\" })")

        (bind "${mod} + SHIFT + K" "hl.dsp.window.move({ direction = \"u\" })")

        (bind "${mod} + SHIFT + J" "hl.dsp.window.move({ direction = \"d\" })")

        # Workspaces
        (bind "${mod} + comma" "hl.dsp.focus({ workspace = \"-1\" })")

        (bind "${mod} + period" "hl.dsp.focus({ workspace = \"+1\" })")

        (bind "${mod} + SHIFT + comma" "hl.dsp.window.move({ workspace = \"-1\" })")

        (bind "${mod} + SHIFT + period" "hl.dsp.window.move({ workspace = \"+1\" })")

        (bind "${mod} + mouse_down" "hl.dsp.focus({ workspace = \"+1\" })")

        (bind "${mod} + mouse_up" "hl.dsp.focus({ workspace = \"-1\" })")

        (bind "${mod} + SHIFT + mouse_down" "hl.dsp.window.move({ workspace = \"+1\" })")

        (bind "${mod} + SHIFT + mouse_up" "hl.dsp.window.move({ workspace = \"-1\" })")

        # Layouts
        (bind "${mod} + tab" cycleLayout)
    ]
    ++ workspaceBinds
    ++ moveWorkspaceBinds
    ++ resizeBinds
    ++ mouseBinds
    ++ mediaBinds
    ++ volumeBrightnessBinds;

    exitSubmapBinds = [
        (bind "Escape" "hl.dsp.submap(\"reset\")")
        (bind "SPACE" "hl.dsp.submap(\"reset\")")
        (bind "CTRL + code:34" "hl.dsp.submap(\"reset\")")
    ];

in
{
    wayland.windowManager.hyprland.settings = {
        # All global binds use the same Lua function.
        bind = globalBinds;
    };

    # Submaps
    wayland.windowManager.hyprland.submaps = {

        # Volume
        Volume.settings.bind = [
            (bindRepeat "U" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 5%+"))

            (bindRepeat "D" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 5%-"))

            (bindRepeat "comma" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 1%-"))

            (bindRepeat "period" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 1%+"))

            (bindRepeat "SHIFT + U" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SOURCE@ 5%+"))

            (bindRepeat "SHIFT + D" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SOURCE@ 5%-"))

            (bindRepeat "SHIFT + comma" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SOURCE@ 1%-"))

            (bindRepeat "SHIFT + period" (exec "wpctl set-volume --limit 1.0 @DEFAULT_AUDIO_SOURCE@ 1%+"))

            (bind "M" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))

            (bind "SHIFT + M" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

            (bind "H" (exec "playerctl previous"))

            (bind "J" (exec "playerctl play-pause"))

            (bind "K" (exec "playerctl stop"))

            (bind "L" (exec "playerctl next"))
        ]
        ++ exitSubmapBinds;

        # Apps
        Apps.settings.bind = [
            (bind "A" (exec "uwsm app -- ${terminal}"))
            (bind "F" (exec "uwsm app -- ${browser}"))
            (bind "O" (exec "uwsm app -- ${notes}"))
            # (bind "C" (exec "uwsm app -- ${codeEditor}"))
            (bind "E" (exec "uwsm app -- ${fileManager}"))

            (bind "N" (exec "uwsm app -- ${terminal} -e nvim"))
            (bind "C" (exec "uwsm app -- ${terminal} -e numr"))
            (bind "D" (exec "uwsm app -- discord"))
            (bind "M" (exec "uwsm app -- spotify"))
            (bind "G" (exec "uwsm app -- steam"))
            (bind "B" (exec "uwsm app -- ${terminal} -e btop"))
            (bind "W" (exec "uwsm app -- waypaper"))
        ]
        ++ exitSubmapBinds;

        # System
        System = {
            onDispatch = "reset";

            settings.bind = [
                (bind "C" (exec "uwsm app -- copyq toggle"))
                (bind "S" (exec "uwsm app -- hyprshot -m region --clipboard-only -zs"))
                (bind "V" (exec "uwsm app -- hyprpwcenter"))
                (bind "N" (exec "uwsm app -- nm-connection-editor"))
                (bind "L" (exec "uwsm app -- hyprlock"))
                (bind "Q" (exec "uwsm app -- hyprshutdown"))

                (bind "catchall" "hl.dsp.submap(\"reset\")")
            ];
        };

        # Rofi
        Rofi = {
            onDispatch = "reset";

            settings.bind = [
                (bind "D" (exec "uwsm app -- rofi -show drun"))
                (bind "W" (exec "uwsm app -- rofi -show window"))
                (bind "R" (exec "uwsm app -- rofi -show run"))
                (bind "S" (exec "uwsm app -- rofi -show ssh"))
                (bind "C" (exec "uwsm app -- rofi -show calc"))

                (bind "catchall" "hl.dsp.submap(\"reset\")")
            ];
        };
        Scratchpad = {
            onDispatch = "reset";

            settings.bind = [
                (scratchpad "A" "terminal" terminal 0.8 0.7)
                (scratchpad "C" "calculator" "${terminal} -e numr" 0.3 0.5)
                (scratchpad "E" "explorer" fileManager 0.75 0.75)
                (scratchpad "B" "btop" "${terminal} -e btop" 0.85 0.8)
                (scratchpad "N" "neovim" "${terminal} -e nvim" 0.9 0.9)

                (bind "X" "hl.dsp.workspace.toggle_special(\"universal\")")

                (bind "SHIFT + X" "hl.dsp.window.move({ workspace = \"special:universal\", follow = false })")

                # Hide active scratchpad
                (bind "code:47" hideScratchpad)

                (bind "catchall" "hl.dsp.submap(\"reset\")")
            ];
        };
        # Window groups
        Groups.settings.bind = [
            # Toggle group
            (bind "G" "hl.dsp.group.toggle()")

            # Navigate between tabs
            (bind "SHIFT + tab" "hl.dsp.group.prev()")
            (bind "tab" "hl.dsp.group.next()")

            # Move active window into a group
            (bind "H" "hl.dsp.window.move({ into_group = \"l\" })")
            (bind "J" "hl.dsp.window.move({ into_group = \"d\" })")
            (bind "K" "hl.dsp.window.move({ into_group = \"u\" })")
            (bind "L" "hl.dsp.window.move({ into_group = \"r\" })")

            # Remove active window from group
            (bind "Q" "hl.dsp.window.move({ out_of_group = true })")

            # Toggle group lock
            (bind "X" "hl.dsp.group.lock({ action = \"toggle\" })")
        ]
        ++ exitSubmapBinds;
    };
}
