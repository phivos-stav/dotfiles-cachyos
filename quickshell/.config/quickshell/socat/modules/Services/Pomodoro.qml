pragma Singleton
import Quickshell
import QtQuick
import qs.settings

// Pomodoro: focus / short break cycles with a long break every `rounds` focus blocks.
// Times come from settings.json "pomodoro". Do Not Disturb is on during focus blocks
// (NotiServer listens to focusMode and sets it back to what it was after). Shown as a live
// activity in the island.
Singleton {
    id: root

    // kept across QML reloads
    property alias running: keep.running
    property alias phase: keep.phase // focus | break | long
    property alias left: keep.left
    property alias done: keep.done // focus blocks finished this session

    PersistentProperties {
        id: keep
        reloadableId: "pomodoro"
        property bool running: false
        property string phase: "focus"
        property int left: 0
        property int done: 0
    }
    // NotiServer turns Do Not Disturb on while this is true
    readonly property bool focusMode: running && phase === "focus" && cfg.dnd

    readonly property var cfg: Config.cfg.pomodoro
    readonly property string text: Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0")
    readonly property string label: phase === "focus" ? "Focus" : phase === "long" ? "Long break" : "Break"

    function minutes(ph) {
        return (ph === "focus" ? cfg.focus : ph === "long" ? cfg.longBreak : cfg.shortBreak) * 60;
    }

    function start() {
        if (running)
            return;
        done = 0;
        enter("focus");
        running = true;
    }

    function stop() {
        if (!running)
            return;
        running = false;
        left = 0;
        notify("Pomodoro stopped", done + " focus block" + (done === 1 ? "" : "s") + " done");
    }

    function toggle() {
        running ? stop() : start();
    }

    // End the current block now and go to the next one.
    function skip() {
        if (running)
            advance();
    }

    function enter(ph) {
        phase = ph;
        left = minutes(ph);
    }

    function advance() {
        if (phase === "focus") {
            done++;
            const long = done % cfg.rounds === 0;
            enter(long ? "long" : "break");
            notify(long ? "Long break" : "Break", "Focus block " + done + " done. Back in " + Math.round(left / 60) + " min.");
        } else {
            enter("focus");
            notify("Focus", Math.round(left / 60) + " minutes. Do Not Disturb is on.");
        }
    }

    function notify(title, body) {
        Quickshell.execDetached(["notify-send", "-a", "Pomodoro", "-i", "/usr/share/icons/breeze-dark/actions/22/chronometer.svg", "-u", "critical", title, body]);
    }

    Timer {
        running: root.running
        interval: 1000
        repeat: true
        onTriggered: {
            if (--root.left <= 0)
                root.advance();
        }
    }
}
