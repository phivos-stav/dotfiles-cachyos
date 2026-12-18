pragma Singleton
import Quickshell
import QtQuick

// Countdown timer + stopwatch. Shown as live activities in the island (it widens while either runs),
// controlled from the Timer card in the control panel, `timer` in a terminal, or IPC
// (qs -c socat ipc call config timerStart 300 Tea).
// Both are kept as wall-clock timestamps, not tick counters: they stay exact under load and survive
// QML reloads (PersistentProperties).
Singleton {
    id: root

    // ---- countdown
    readonly property bool timerOn: keep.timerTotal > 0
    readonly property bool timerPaused: timerOn && keep.timerPausedLeft >= 0
    readonly property int timerTotal: keep.timerTotal
    readonly property string timerLabel: keep.timerLabel
    // ms left, ticking
    readonly property real timerLeftMs: !timerOn ? 0 : timerPaused ? keep.timerPausedLeft : Math.max(0, keep.timerEnd - now)
    readonly property int timerLeft: Math.ceil(timerLeftMs / 1000)
    readonly property real timerProgress: timerOn ? timerLeftMs / (keep.timerTotal * 1000) : 0
    readonly property string timerText: fmt(timerLeft)

    // ---- stopwatch
    readonly property bool swOn: keep.swStart > 0 || keep.swAcc > 0
    readonly property bool swRunning: keep.swStart > 0
    readonly property real swMs: keep.swAcc + (swRunning ? now - keep.swStart : 0)
    readonly property string swText: fmt(Math.floor(swMs / 1000))

    property real now: Date.now()

    PersistentProperties {
        id: keep
        reloadableId: "timers"
        property int timerTotal: 0 // seconds; 0 = no timer
        property real timerEnd: 0 // epoch ms while running
        property real timerPausedLeft: -1 // ms left while paused, -1 while running
        property string timerLabel: ""
        property real swStart: 0 // epoch ms of the current running stretch, 0 = paused/stopped
        property real swAcc: 0 // ms from earlier stretches
    }

    // h:mm:ss past an hour, m:ss below
    function fmt(s) {
        s = Math.max(0, Math.floor(s));
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, sec = String(s % 60).padStart(2, "0");
        return h > 0 ? h + ":" + String(m).padStart(2, "0") + ":" + sec : m + ":" + sec;
    }

    // "90", "90s", "5m", "1h30m", "1:30" (m:s), "1:00:00" -> seconds (0 if it can't be read)
    function parse(str) {
        str = String(str).trim().toLowerCase();
        if (/^\d+(:\d{1,2}){1,2}$/.test(str))
            return str.split(":").reduce((a, p) => a * 60 + parseInt(p), 0);
        const re = /(\d+(?:\.\d+)?)\s*(h|m|s)?/g;
        let total = 0, hit = false, m;
        while ((m = re.exec(str)) !== null) {
            hit = true;
            total += parseFloat(m[1]) * (m[2] === "h" ? 3600 : m[2] === "s" ? 1 : m[2] === "m" ? 60 : 60);
        }
        // a bare number with no unit means minutes ("timer 5"), except written as seconds above
        return hit ? Math.round(total) : 0;
    }

    function timerStart(seconds, label) {
        if (seconds <= 0)
            return;
        keep.timerTotal = seconds;
        keep.timerEnd = Date.now() + seconds * 1000;
        keep.timerPausedLeft = -1;
        keep.timerLabel = label ?? "";
        now = Date.now();
    }
    function timerPauseToggle() {
        if (!timerOn)
            return;
        if (timerPaused) {
            keep.timerEnd = Date.now() + keep.timerPausedLeft;
            keep.timerPausedLeft = -1;
        } else {
            keep.timerPausedLeft = Math.max(0, keep.timerEnd - Date.now());
        }
        now = Date.now();
    }
    function timerAdd(seconds) {
        if (!timerOn)
            return timerStart(seconds, "");
        keep.timerTotal += seconds;
        if (timerPaused)
            keep.timerPausedLeft += seconds * 1000;
        else
            keep.timerEnd += seconds * 1000;
        now = Date.now();
    }
    function timerCancel() {
        keep.timerTotal = 0;
        keep.timerEnd = 0;
        keep.timerPausedLeft = -1;
        keep.timerLabel = "";
    }

    function swToggle() {
        if (swRunning) {
            keep.swAcc += Date.now() - keep.swStart;
            keep.swStart = 0;
        } else {
            keep.swStart = Date.now();
        }
        now = Date.now();
    }
    function swReset() {
        keep.swStart = 0;
        keep.swAcc = 0;
    }

    function finish() {
        const label = keep.timerLabel;
        const total = keep.timerTotal;
        timerCancel();
        Quickshell.execDetached(["notify-send", "-a", "Timer", "-u", "critical", "-i", "alarm-symbolic", label !== "" ? label : "Time's up", fmt(total) + " timer finished"]);
        Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga"]);
    }

    // ticks only while something runs; 4x a second so the seconds flip on time
    Timer {
        running: (root.timerOn && !root.timerPaused) || root.swRunning
        interval: 250
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.now = Date.now();
            if (root.timerOn && !root.timerPaused && root.now >= keep.timerEnd)
                root.finish();
        }
    }
}
