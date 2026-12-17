function peaclock --description 'peaclock as a desktop widget (below all windows), wallpaper-themed'
    # Under Hyprland, run in a kitty panel on the layer-shell "bottom" layer:
    # above the wallpaper, below every normal window. Click it to focus,
    # middle-click to close. SUPER + ALT + W toggles drag/close edit mode
    # (bindings.lua), which saves the position to ~/.local/state/desktop-widgets.
    if set -q HYPRLAND_INSTANCE_SIGNATURE; and not set -q TUI_FLOAT
        set -l pos 63 43
        set -l saved ~/.local/state/desktop-widgets/peaclock
        test -r $saved; and set pos (string split ' ' -- (string trim < $saved))
        TUI_FLOAT=1 kitty +kitten panel --detach --class TUI.peaclock \
            --layer=bottom --edge=none --output-name=DP-3 \
            --margin-left=$pos[1] --margin-top=$pos[2] --columns=305px --lines=183px \
            --focus-policy=on-demand --exclusive-zone=0 --override-exclusive-zone \
            -o 'mouse_map middle press ungrabbed close_os_window' \
            peaclock --config-dir ~/.config/peaclock $argv >/dev/null 2>&1
        return
    end
    command peaclock --config-dir ~/.config/peaclock $argv
end
