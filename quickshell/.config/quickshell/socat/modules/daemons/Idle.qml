import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.modules.Services

// Idle lock + screen off (Caelestia did this with its IdleMonitors; socat had none).
// Paused while media plays. Caffeine and game mode hold a Wayland idle inhibitor
// (Bar.qml), which these monitors respect, as do fullscreen videos in browsers.
Scope {
    id: root

    readonly property int lockAfter: 600 // seconds
    readonly property int screenOffAfter: 660
    readonly property bool active: !Media.playing

    IdleMonitor {
        enabled: root.active
        timeout: root.lockAfter
        respectInhibitors: true
        onIsIdleChanged: if (isIdle) Toggles.lock()
    }

    IdleMonitor {
        enabled: root.active
        timeout: root.screenOffAfter
        respectInhibitors: true
        onIsIdleChanged: Hyprland.dispatch(`hl.dsp.dpms({ action = "${isIdle ? "disable" : "enable"}" })`)
    }
}
