import QtQuick
import Quickshell
import qs.settings
import qs.modules.Services

// Automatic game mode: while a window whose class matches settings game.classes is open,
// game mode is on (no animations/blur/shadows/gaps) and, with game.autoRes, the Odyssey is
// switched to 1080p @ 120 Hz. Both go back when the last game window closes (after 3 s, so
// launchers that swap windows don't flap). A game mode you turned on by hand is left alone.
Scope {
    id: root

    readonly property var re: {
        try {
            return new RegExp(Config.cfg.game.classes, "i");
        } catch (e) {
            return null;
        }
    }
    readonly property var games: re ? Clients.list.filter(c => re.test(c.class ?? "") || re.test(c.initialClass ?? "")) : []
    readonly property bool gameOpen: Config.cfg.game.auto && games.length > 0

    property bool autoGameMode: false // we turned game mode on
    property bool autoRes: false // we switched the Odyssey to 1080p

    onGameOpenChanged: {
        if (gameOpen) {
            offDelay.stop();
            if (!autoGameMode && !autoRes)
                begin();
        } else {
            offDelay.restart();
        }
    }

    function begin() {
        const name = games[0]?.title || games[0]?.class || "game";
        if (Config.cfg.game.autoRes && Display.mode === "1440") {
            autoRes = true;
            Display.set("1080");
        }
        if (!Toggles.gameMode) {
            autoGameMode = true;
            Toggles.gameMode = true;
        }
        if (autoRes || autoGameMode)
            Quickshell.execDetached(["notify-send", "-a", "Game mode", "-i", "input-gaming", "Game mode on", name + (autoRes ? " · 1080p @ 120 Hz" : "")]);
    }

    function end() {
        if (autoGameMode) {
            autoGameMode = false;
            Toggles.gameMode = false;
        }
        if (autoRes) {
            autoRes = false;
            Display.set("1440");
        }
    }

    Timer {
        id: offDelay
        interval: 3000
        onTriggered: if (!root.gameOpen) root.end()
    }
}
