pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import Quickshell.Hyprland
import qs.settings

Singleton {
    id: root
    // kept across QML reloads (config edits), so the toggles don't silently switch off
    property alias nightLight: keep.nightLight
    property alias caffeine: keep.caffeine
    property alias gameMode: keep.gameMode
    // running jobs shown as a spinner chip in the island (`busy <command>`, shell-do activity-start/stop)
    property alias jobs: keep.jobs

    PersistentProperties {
        id: keep
        reloadableId: "toggles"
        property bool nightLight: false
        property bool caffeine: false
        property bool gameMode: false
        property list<string> jobs: [] // a QStringList: plain JS arrays can't cross into the reloaded engine
    }

    function jobStart(label: string): void {
        jobs = jobs.concat([label || "Working"]);
    }
    function jobStop(label: string): void {
        const i = jobs.indexOf(label || "Working");
        if (i < 0)
            return;
        const next = jobs.slice();
        next.splice(i, 1);
        jobs = next;
    }
    readonly property bool recording: recorder.running
    readonly property bool airplane: !Network.wifiEnabled && !Bt.enabled

    // `hyprctl reload` (samsung-res, config edits) drops the game-mode options: put them back
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded" && root.gameMode) {
                game.running = false;
                game.running = true;
            }
        }
    }

    onGameModeChanged: {
        // Lua config: `hyprctl keyword` is gone ("unknown request"); eval hl.config instead.
        game.command = gameMode ? ["hyprctl", "eval", "hl.config({ animations = { enabled = false }, decoration = { blur = { enabled = false }, shadow = { enabled = false } }, general = { gaps_in = 0, gaps_out = 0 } })"] : ["hyprctl", "reload"];
        game.running = true;
    }

    signal lockRequested
    signal sleepRequested

    // lock first, suspend once the compositor confirms the lock (LockScreen.qml)
    function sleep() {
        sleepRequested();
    }

    function lock() {
        lockRequested();
    }

    // Show the picture here, and let theme-apply pick colours from it (matugen): it
    // themes the apps and writes socat's base16-dynamic scheme.
    function setWallpaper(path: string): void {
        if (path === "")
            return;
        Config.cfg.wallpaper.wallpaper = path;
        Config.save();
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/theme-apply", path]);
    }

    function toggleAirplane() {
        const radiosOn = airplane;
        if (Network.wifiEnabled !== radiosOn)
            Network.toggleWifi();
        if (Bt.enabled !== radiosOn)
            Bt.toggle();
    }

    function capture() {
        Quickshell.execDetached(["sh", "-c", "sleep 0.4; mkdir -p ~/Pictures/Screenshots; f=~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png; g=$(slurp) && grim -g \"$g\" \"$f\" && wl-copy < \"$f\" && notify-send -a Screenshot -i \"$f\" \"Screenshot copied\" \"Saved to ~/Pictures/Screenshots/$(basename \"$f\")\""]);
    }

    function toggleRecording() {
        if (recorder.running)
            recorder.signal(2);
        else
            recorder.running = true;
    }

    Process {
        id: game
    }

    Process {
        running: root.nightLight
        command: ["gammastep", "-O", "4000"]
    }

    Process {
        running: root.caffeine
        command: ["sh", "-c", "for i in systemd-inhibit elogind-inhibit; do command -v $i >/dev/null && exec $i --what=idle:sleep --who=quickshell --why=\"Awake toggle\" sleep infinity; done; exec sleep infinity"]
    }

    Process {
        id: recorder
        command: ["sh", "-c", "mkdir -p ~/Videos && exec wf-recorder -f ~/Videos/rec-$(date +%F_%H-%M-%S).mp4"]
    }

}
