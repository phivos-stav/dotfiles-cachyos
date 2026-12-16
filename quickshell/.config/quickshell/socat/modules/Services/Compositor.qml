pragma Singleton
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick

Singleton {
    id: root

    readonly property ShellScreen liveScreen: ToplevelManager.activeToplevel?.screens?.[0] ?? null

    /* Hyprland's focused monitor (follows the cursor/keyboard even on an empty workspace);
     * the active window's screen was used before, which lagged on empty workspaces. */
    readonly property string monName: Hyprland.focusedMonitor?.name ?? ""

    property ShellScreen focusedScreen: Quickshell.screens[0] ?? null

    function sync() {
        const s = Quickshell.screens.find(x => x.name === monName);
        if (s)
            root.focusedScreen = s;
        else if (liveScreen)
            root.focusedScreen = liveScreen;
    }

    onMonNameChanged: sync()
    onLiveScreenChanged: sync()
    Component.onCompleted: sync()
}
