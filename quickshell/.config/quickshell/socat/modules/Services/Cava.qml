pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root
    property var levels: [0, 0, 0, 0, 0]
    property bool active: false

    Timer {
        id: hold
        interval: 1500
        onTriggered: root.active = false
    }

    Timer {
        id: respawn
        interval: 2000
        onTriggered: cava.running = true
    }

    Process {
        id: cava
        running: true
        command: ["cava", "-p", Quickshell.shellPath("settings/cava.conf")]
        onExited: respawn.start()
        stdout: SplitParser {
            onRead: line => {
                const parts = line.split(";");
                const values = [];
                for (let i = 0; i < 5; i++) {
                    const v = Number(parts[i]);
                    const lv = isFinite(v) ? Math.min(v / 100, 1) : 0;
                    values.push(lv < 0.04 ? 0 : lv); // cava's 1-3% idle noise counts as silence
                }
                // only publish real changes: cava streams zeros at full framerate in silence,
                // and every new array made both bars repaint ~60x/s (dropped frames in animations)
                const prev = root.levels;
                let same = prev.length === values.length;
                for (let i = 0; same && i < values.length; i++)
                    same = prev[i] === values[i];
                if (!same)
                    root.levels = values;
                if (values.some(v => v > 0.02)) {
                    root.active = true;
                    hold.restart();
                }
            }
        }
    }
}
