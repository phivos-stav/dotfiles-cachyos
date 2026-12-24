pragma Singleton
import Quickshell
import QtQuick
import qs.settings

// Synced lyrics for the playing track, from lrclib.net (free, no key). Looked up once per
// track (title + artist + album + length), kept in memory for the session. `line` is the
// current line, `next` the one after; both "" when there are no synced lyrics.
Singleton {
    id: root

    readonly property var player: Media.player
    readonly property bool enabled: Config.cfg.island.lyrics
    readonly property string key: player && Media.title !== "" ? Media.artist + "\u0000" + Media.title : ""
    property var lines: [] // [{t: seconds, text}]
    property int index: -1
    readonly property bool has: enabled && lines.length > 0 && Media.playing
    readonly property string line: has && index >= 0 ? lines[index].text : ""
    readonly property string next: has && index + 1 < lines.length ? lines[index + 1].text : ""

    property var cache: ({})
    property int requestId: 0

    onKeyChanged: fetch()
    onEnabledChanged: if (enabled) fetch()

    function parse(lrc) {
        const out = [];
        for (const raw of (lrc || "").split("\n")) {
            const text = raw.replace(/\[[^\]]*\]/g, "").trim();
            const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
            let m;
            while ((m = re.exec(raw)) !== null)
                out.push({ t: Number(m[1]) * 60 + Number(m[2]), text: text });
        }
        return out.sort((a, b) => a.t - b.t);
    }

    function fetch() {
        lines = [];
        index = -1;
        if (!enabled || key === "")
            return;
        if (cache[key] !== undefined) {
            lines = cache[key];
            return;
        }
        const id = ++requestId;
        const k = key;
        const p = player;
        if (p.lengthSupported && p.length > 3600)
            return; // lrclib rejects anything over an hour (videos, mixes)
        let url = "https://lrclib.net/api/get?track_name=" + encodeURIComponent(Media.title) + "&artist_name=" + encodeURIComponent(Media.artist);
        if (p.metadata && p.metadata["xesam:album"])
            url += "&album_name=" + encodeURIComponent(p.metadata["xesam:album"]);
        if (p.lengthSupported && p.length >= 1)
            url += "&duration=" + Math.round(p.length);
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            let parsed = [];
            if (xhr.status === 200) {
                try {
                    parsed = root.parse(JSON.parse(xhr.responseText).syncedLyrics);
                } catch (e) {
                    console.warn("lyrics: parse failed:", e);
                }
            }
            if (xhr.status !== 200 && xhr.status !== 404)
                console.warn("lyrics: lrclib", xhr.status, "for", k.replace("\u0000", " - "));
            if (xhr.status === 200 || xhr.status === 404 || xhr.status === 400)
                root.cache[k] = parsed; // remember misses and rejected lookups too; network errors retry next time
            if (id === root.requestId)
                root.lines = parsed;
        };
        xhr.open("GET", url);
        xhr.send();
    }

    // Find the line for the current position (MPRIS position only updates when asked).
    Timer {
        running: root.has
        interval: 250
        repeat: true
        onTriggered: {
            const p = root.player;
            if (!p)
                return;
            p.positionChanged();
            const pos = p.position + 0.2;
            let i = root.index;
            if (i < 0 || i >= root.lines.length || root.lines[i].t > pos)
                i = -1;
            while (i + 1 < root.lines.length && root.lines[i + 1].t <= pos)
                i++;
            root.index = i;
        }
    }
}
