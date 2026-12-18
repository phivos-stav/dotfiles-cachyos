import Quickshell
import Quickshell.Io
import qs.modules.Services
import qs.settings
import qs.modules.notifications

IpcHandler {
    id: handler
    target: "config"
    function reload() {
        Quickshell.reload(false);
    }
    function openPicker() {
        WidgetTracker.toggle("colors", Compositor.focusedScreen);
    }
    function toggleWallpapers() {
        WidgetTracker.toggle("wallpapers", Compositor.focusedScreen);
    }
    function toggleLauncher() {
        Island.togglePage("launcher", Compositor.focusedScreen);
    }
    function toggleControl() {
        Island.togglePage("main", Compositor.focusedScreen);
    }
    function toggleDnd() {
        NotiServer.dnd = !NotiServer.dnd;
    }
    function toggleClipboard() {
        Island.togglePage("clipboard", Compositor.focusedScreen);
    }
    function togglePower() {
        Island.togglePage("power", Compositor.focusedScreen);
    }
    function openPower() {
        Island.showPage("power", Compositor.focusedScreen);
    }
    function closePower() {
        if (Island.page === "power")
            Island.dismiss();
    }
    function osdBrightness() {
        Brightness.refresh();
        Island.showOsd("brightness");
    }
    function resetWidgets() {
        const layout = Config.cfg.widgets.layout;
        for (const key of ["clock", "calendar", "music", "weather", "system", "discord"]) {
            layout[key + "Screen"] = "";
            layout[key + "X"] = -1;
            layout[key + "Y"] = -1;
        }
    }
    function closeWidgets() {
        WidgetTracker.close();
    }
    function volumeUp() {
        Audio.adjust(0.05);
    }
    function volumeDown() {
        Audio.adjust(-0.05);
    }
    function toggleMute() {
        Audio.toggleMute();
    }
    function toggleMic() {
        Audio.toggleMic();
    }
    function brightnessUp() {
        Brightness.set(Math.min(1, Brightness.value + 0.05));
    }
    function brightnessDown() {
        Brightness.set(Math.max(0.01, Brightness.value - 0.05));
    }
    function playPause() {
        Media.toggle();
    }
    function nextTrack() {
        Media.next();
    }
    function prevTrack() {
        Media.previous();
    }
    function toggleCaffeine() {
        Toggles.caffeine = !Toggles.caffeine;
    }
    function toggleNightLight() {
        Toggles.nightLight = !Toggles.nightLight;
    }
    function toggleGameMode() {
        Toggles.gameMode = !Toggles.gameMode;
    }
    function toggleRecording() {
        Toggles.toggleRecording();
    }
    function screenshot() {
        Toggles.capture();
    }
    function lock() {
        Toggles.lock();
    }
    function togglePomodoro() {
        Pomodoro.toggle();
    }
    function skipPomodoro() {
        Pomodoro.skip();
    }
    function toggleResolution() {
        Display.toggle();
    }
    // countdown timer + stopwatch (the `timer` command wraps these)
    function timerStart(spec: string, label: string): string {
        const secs = Timers.parse(spec);
        if (secs <= 0)
            return "can't read a duration from \"" + spec + "\" (try 90s, 5m, 1h30m, 2:30)";
        Timers.timerStart(secs, label);
        return "timer " + Timers.fmt(secs) + (label !== "" ? " (" + label + ")" : "");
    }
    function timerAdd(spec: string): void {
        const secs = Timers.parse(spec);
        if (secs > 0)
            Timers.timerAdd(secs);
    }
    function timerPause(): void {
        Timers.timerPauseToggle();
    }
    function timerCancel(): void {
        Timers.timerCancel();
    }
    function stopwatchToggle(): void {
        Timers.swToggle();
    }
    function stopwatchReset(): void {
        Timers.swReset();
    }
    function timerStatus(): string {
        const out = [];
        if (Timers.timerOn)
            out.push("timer " + Timers.timerText + " left" + (Timers.timerPaused ? " (paused)" : "") + (Timers.timerLabel !== "" ? " · " + Timers.timerLabel : ""));
        if (Timers.swOn)
            out.push("stopwatch " + Timers.swText + (Timers.swRunning ? "" : " (paused)"));
        return out.length ? out.join("\n") : "nothing running";
    }

    // busy chip in the island: `busy <command>` wraps a long job with these
    function activityStart(label: string): void {
        Toggles.jobStart(label);
    }
    function activityStop(label: string): void {
        Toggles.jobStop(label);
    }
    function activityClear(): void {
        Toggles.jobs = [];
    }
    function setWallpaper(path: string): void {
        Toggles.setWallpaper(path);
    }
    function clearNotifs() {
        for (const n of NotiServer.notifications.slice())
            n.dismiss();
        NotiServer.history = [];
        NotiServer.unread = 0;
    }
    // Next audio output (sink), wrapping around; shows the volume OSD with the new device.
    function cycleOutput() {
        const sinks = Audio.sinks;
        if (sinks.length < 2)
            return;
        const i = sinks.indexOf(Audio.defaultAudio);
        const next = sinks[(i + 1) % sinks.length];
        Audio.setDefaultSink(next);
        Quickshell.execDetached(["notify-send", "-a", "Audio", "-i", "audio-speakers", "Output", next.description || next.name]);
    }
}
