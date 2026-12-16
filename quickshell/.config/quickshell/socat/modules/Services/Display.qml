pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// The Samsung Odyssey mode that ~/.local/bin/samsung-res saves (1080 = 120 Hz, 1440 = 60 Hz
// through the dock).
Singleton {
    id: root

    property string mode: "1440"
    readonly property string label: mode === "1080" ? "1080p · 120 Hz" : "1440p · 60 Hz"
    property bool busy: false

    function set(m: string): void {
        if (busy)
            return;
        busy = true;
        switcher.command = [Quickshell.env("HOME") + "/.local/bin/samsung-res", m];
        switcher.running = true;
    }
    function toggle(): void {
        set("toggle");
    }

    FileView {
        id: stateFile
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/hypr/samsung-mode"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.mode = text().trim() === "1080" ? "1080" : "1440"
    }

    Process {
        id: switcher
        onExited: {
            root.busy = false;
            stateFile.reload();
        }
    }
}
