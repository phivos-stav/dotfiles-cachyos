pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

// Is anything recording the microphone or using the camera? Drives the privacy chip in the island
// (iOS orange / green dot).
//  - mic: PipeWire capture streams (media.class Stream/Input/Audio). Streams that record a sink's
//    monitor (cava's equalizer, stream.capture.sink = true) are not the microphone and don't count.
//  - camera: PipeWire video capture streams, or any process holding /dev/video* open (apps that use
//    V4L2 directly never show up in PipeWire), checked every 3 s with fuser.
Singleton {
    id: root

    readonly property var streams: (Pipewire.nodes?.values ?? []).filter(n => n?.isStream)
    readonly property var micApps: streams.filter(n => {
        const p = n.properties ?? {};
        return p["media.class"] === "Stream/Input/Audio" && p["stream.capture.sink"] !== "true";
    }).map(n => n.properties["application.name"] || n.name)
    readonly property bool micInUse: micApps.length > 0
    readonly property bool pwCamera: streams.some(n => (n.properties ?? {})["media.class"] === "Stream/Input/Video")
    property bool devCamera: false
    readonly property bool cameraInUse: pwCamera || devCamera
    readonly property bool active: micInUse || cameraInUse

    PwObjectTracker {
        objects: root.streams
    }

    Process {
        id: fuser
        command: ["sh", "-c", "ls /dev/video* >/dev/null 2>&1 || exit 1; exec fuser -s /dev/video*"]
        onExited: code => root.devCamera = code === 0
    }

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        interval: 3000
        onTriggered: fuser.running = true
    }
}
