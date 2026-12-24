pragma Singleton
import Quickshell
import QtQuick
import qs.settings

// Open game windows: those whose class matches settings game.classes.
Singleton {
    id: root

    readonly property var re: {
        try {
            return new RegExp(Config.cfg.game.classes, "i");
        } catch (e) {
            return null;
        }
    }
    readonly property var list: re ? Clients.list.filter(c => re.test(c.class ?? "") || re.test(c.initialClass ?? "")) : []

    // is a game on the workspace this Hyprland monitor is showing?
    function visibleOn(mon): bool {
        const ws = mon?.activeWorkspace?.id;
        return ws !== undefined && list.some(c => c.monitor === mon.id && c.workspace?.id === ws);
    }
}
