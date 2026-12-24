import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs
import qs.settings
import qs.widgets
import qs.modules.Services
import qs.modules.notifications
import qs.modules.applets

Variants {
    model: Quickshell.screens
    delegate: PanelWindow {
        id: root
        required property ShellScreen modelData
        readonly property int hh: Config.cfg.bar.height
        // Floating pill like the iPhone's Dynamic Island. (Set to true for the old notch glued to the top edge;
        // this deliberately ignores bar.hang from settings.json so a stale setting can't bring the notch back.)
        readonly property bool hang: false
        readonly property int topGap: hang ? 0 : Config.cfg.bar.margin
        readonly property bool mine: (Compositor.focusedScreen ?? modelData) === modelData
        readonly property bool expanded: Island.open && Island.screen === modelData && WidgetTracker.current === ""
        /* a game is showing on this monitor: no notification/track/event pops and no music activity here,
         * so the bar doesn't repaint over it (the other monitors' bars still show them) */
        readonly property bool gameHere: Games.visibleOn(Hyprland.monitorFor(modelData))
        readonly property string mode: expanded ? "full" : (mine && Island.osdOn ? "osd" : (Island.popOn && !gameHere ? "pop" : "idle"))
        readonly property string wantPage: expanded ? Island.page : ""
        /* the launcher and the control panel take over the whole island: the bar row gets sucked up out of view */
        readonly property bool launching: expanded && (Island.page === "launcher" || Island.page === "main" || Island.page === "clipboard")
        property string livePage: ""

        /* fullscreen: Hyprland covers the Top layer, so while this monitor's workspace has a fullscreen
         * window the bar (always on Overlay) slides out of sight. Pushing the mouse against the top edge
         * (fsEdge below), opening the island, or an OSD/pop brings it back; it hides again after the
         * mouse leaves it. Backup: Bar.qml.pre-fullscreen */
        readonly property bool fsHere: Hyprland.monitorFor(modelData)?.activeWorkspace?.hasFullscreen ?? false
        /* auto-hide (OLED/burn-in): screens whose "model name" matches settings bar.autoHideScreens
         * behave as if always fullscreen: the bar stays out of sight until the mouse hits the top edge */
        readonly property bool autoHideHere: {
            const re = Config.cfg.bar.autoHideScreens;
            return re !== "" && new RegExp(re).test((modelData?.model ?? "") + " " + modelData?.name);
        }
        readonly property bool hideHere: fsHere || autoHideHere
        property bool peek: false
        readonly property bool fsHidden: hideHere && !peek && mode === "idle"
        onHideHereChanged: peek = false

        Timer {
            id: peekTimer
            interval: 700
            running: root.peek && !islHov.hovered && !edgeArea.containsMouse && root.mode === "idle"
            onTriggered: root.peek = false
        }

        /* wake-up zone. Stays mapped the whole time the screen hides its bar (unmapping/remapping
         * under the pointer made hover flaky). Hidden: 2px full-width strip + (no fullscreen) the
         * island's own footprint, exactly as wide as the island so every point of it is either
         * island or the bridge above it once shown. Shown: only the strip + the topGap bridge above
         * the island, so it never covers (and steals clicks from) the island itself. */
        PanelWindow {
            id: fsEdge
            screen: root.modelData
            visible: root.hideHere
            anchors {
                top: true
                left: true
                right: true
            }
            readonly property bool zoneOn: !root.fsHere
            implicitHeight: root.topGap + root.hh
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "qs-bar-edge"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {
                item: edgeStrip
                Region {
                    item: fsEdge.zoneOn ? edgeZone : edgeNone
                }
            }
            Item {
                id: edgeStrip
                width: parent.width
                height: 2
            }
            Item {
                id: edgeNone
                width: 0
                height: 0
            }
            Item {
                id: edgeZone
                width: Math.round(root.idleW)
                height: root.peek ? root.topGap : root.topGap + root.hh
                x: Math.round((parent.width - width) / 2)
            }
            MouseArea {
                id: edgeArea
                anchors.fill: parent
                hoverEnabled: true
                onContainsMouseChanged: if (containsMouse) root.peek = true
            }
        }

        onWantPageChanged: {
            if (wantPage === "") {
                unloadTimer.restart();
                return;
            }
            unloadTimer.stop();
            if (livePage === wantPage) {
                livePage = "";
                Qt.callLater(() => livePage = wantPage);
            } else {
                livePage = wantPage;
            }
        }

        Timer {
            id: unloadTimer
            interval: 400
            onTriggered: root.livePage = ""
        }

        readonly property int edge: 20
        readonly property real idleW: Math.round(idle.contentW + edge * 2)
        readonly property real targetW: mode === "full" ? (Island.page === "launcher" ? (launcher.item ? launcher.item.implicitWidth : 560) : Island.page === "clipboard" ? (clip.item ? clip.item.implicitWidth : 560) : Island.page === "main" ? panel.implicitWidth : 516) : mode === "osd" ? 280 : mode === "pop" ? popW : idleW
        readonly property int popH: Island.popKind === "notif" ? 84 : 72
        readonly property int popW: Island.popKind === "notif" ? 392 : 340
        readonly property int themesH: 440
        readonly property int wallsH: 215
        readonly property int powerH: 160
        readonly property real launcherH: launcher.item ? launcher.item.implicitHeight : 68 + Config.cfg.launcher.maxRows * 40
        readonly property real clipH: clip.item ? clip.item.implicitHeight : 480
        readonly property real targetH: mode === "full" ? (Island.page === "launcher" ? launcherH : Island.page === "clipboard" ? clipH : Island.page === "main" ? panel.implicitHeight : hh + (Island.page === "themes" ? themesH : Island.page === "walls" ? wallsH : Island.page === "power" ? powerH : panel.implicitHeight)) : mode === "pop" ? popH : hh

        readonly property real osdValue: Island.osdKind === "volume" ? (Audio.muted ? 0 : Math.min(1, Audio.defaultAudio?.audio.volume ?? 0)) : Brightness.value
        readonly property string osdIcon: Island.osdKind === "volume" ? (Audio.defaultAudio ? Audio.getVolumeIcon(Audio.defaultAudio) : "speaker-none") : "sun-dim"

        screen: modelData
        anchors.top: true
        margins.top: root.topGap
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"
        WlrLayershell.layer: WlrLayer.Overlay // always: Quickshell does not move a live surface between layers, and Top is hidden under fullscreen windows
        WlrLayershell.keyboardFocus: expanded && (Island.page === "power" || Island.page === "launcher" || Island.page === "clipboard") ? WlrKeyboardFocus.Exclusive : expanded && (Island.page === "themes" || Island.page === "walls") ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        implicitWidth: 656 // (2048 - 656) / 2 = 696 logical = 870 px at 125%: whole pixels, so the bar isn't resampled
        implicitHeight: Math.min((modelData?.height ?? 0) - root.topGap, 1000)
        exclusiveZone: autoHideHere ? 0 : hh // auto-hide screens give windows the space; Hyprland already adds margins.top (topGap); "hh + topGap" counted it twice
        mask: Region {
            item: root.fsHidden ? noMask : islMask
        }
        /* input region = the island's box without its hide/show Translate: a Region follows item
         * geometry, not transforms, so masking `isl` itself left the input area stuck off-screen
         * after an auto-hide peek (hover never reached the island, so it hid again) */
        Item {
            id: islMask
            x: isl.x
            y: isl.y
            width: isl.width
            height: isl.height
        }
        Item {
            id: noMask
            width: 0
            height: 0
        }

        /* wallpaper in screen coordinates (this window is centred at the top of the screen):
         * the control panel's liquid glass refracts and blurs this */
        Image {
            id: wall
            visible: false
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            x: -Math.round(((root.modelData?.width ?? 0) - root.width) / 2)
            y: -root.topGap
            width: (root.modelData?.width ?? 0)
            height: (root.modelData?.height ?? 0)
            sourceSize: Qt.size(width, height)
            source: Config.cfg.wallpaper.wallpaper !== "" ? Qt.resolvedUrl(Config.cfg.wallpaper.wallpaper) : ""
        }

        IdleInhibitor {
            window: root
            enabled: Toggles.caffeine || Toggles.gameMode
        }

        Item {
            id: isl
            anchors.top: parent.top
            opacity: root.fsHidden ? 0 : 1
            transform: Translate {
                y: root.fsHidden ? -(root.hh + root.topGap + 24) : 0
                Behavior on y {
                    NumberAnimation {
                        duration: 260
                        easing.type: Easing.OutCubic
                    }
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }
            HoverHandler {
                id: islHov
            }
            x: Math.round((parent.width - width) / 2)
            property real animW: tw
            property real animH: th
            // spring state + constants per axis (k = w^2, c = 2*zeta*w, see tune())
            property real vW: 0
            property real vH: 0
            property real kW: 400
            property real cW: 40
            property real kH: 400
            property real cH: 40
            property string modeW
            property string modeH
            readonly property real tw: root.targetW
            readonly property real th: root.targetH
            /* corner radii: tight when idle (notch / capsule), generous when expanded like Apple's island.
             * Idle floating island is a perfect capsule (radius = height / 2). */
            property real rBase: root.mode === "full" ? (Island.page === "main" && panel.mac ? 26 : (root.hang ? 28 : 36)) : root.mode === "pop" ? 34 : (root.hang ? 16 : root.hh / 2)
            readonly property real r: Math.min(height / 2, rBase)
            // radius of the concave "ears" where the notch flows into the screen edge; grows when expanded
            property real ear: root.mode === "full" ? 18 : 10
            readonly property real topR: root.hang ? 0 : r

            Behavior on rBase {
                NumberAnimation {
                    duration: 380
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.smooth
                }
            }
            Behavior on ear {
                NumberAnimation {
                    duration: 380
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.smooth
                }
            }

            /* whole pixels only, and an even width so the island stays exactly centered */
            width: Math.max(40, Math.round(animW / 2) * 2)
            height: Math.max(root.hh, Math.round(animH))

            /* Size is driven by a real damped spring instead of a fixed-length easing, tuned the macOS way
             * (SwiftUI .smooth / .snappy): near-critical damping, so it glides and settles without wobbling.
             *  - opening is a confident spring with only a whisper of overshoot in width,
             *  - closing is quick and clean (no bounce),
             *  - small target changes (workspace dots growing) track tightly,
             *  - retargeting mid-flight keeps the velocity, so hovering in and out never snaps or restarts. */
            function tune(axis, delta, modeChanged) {
                let response, zeta;
                if (modeChanged) {
                    if (delta > 0) {
                        response = axis === "w" ? 0.36 : 0.40;
                        zeta = axis === "w" ? 0.88 : 0.96;
                    } else {
                        response = 0.26;
                        zeta = 1.0;
                    }
                } else if (Math.abs(delta) > 30) {
                    response = 0.32;
                    zeta = 0.96;
                } else {
                    response = 0.2;
                    zeta = 1.0;
                }
                const w = 2 * Math.PI / response;
                if (axis === "w") {
                    kW = w * w;
                    cW = 2 * zeta * w;
                } else {
                    kH = w * w;
                    cH = 2 * zeta * w;
                }
            }

            function stepSpring(dt) {
                if (dt <= 0)
                    return;
                dt = Math.min(dt, 0.05);
                const n = Math.max(1, Math.ceil(dt / 0.004));
                const h = dt / n;
                for (let i = 0; i < n; i++) {
                    vW += (-kW * (animW - tw) - cW * vW) * h;
                    animW += vW * h;
                    vH += (-kH * (animH - th) - cH * vH) * h;
                    animH += vH * h;
                }
                if (Math.abs(animW - tw) < 0.05 && Math.abs(vW) < 0.5 && Math.abs(animH - th) < 0.05 && Math.abs(vH) < 0.5) {
                    animW = tw;
                    animH = th;
                    vW = 0;
                    vH = 0;
                    driver.running = false;
                }
            }

            FrameAnimation {
                id: driver
                onTriggered: isl.stepSpring(frameTime)
            }

            onTwChanged: {
                tune("w", tw - animW, root.mode !== modeW);
                modeW = root.mode;
                driver.running = true;
            }
            onThChanged: {
                tune("h", th - animH, root.mode !== modeH);
                modeH = root.mode;
                driver.running = true;
            }

            HoverHandler {
                onHoveredChanged: Island.hoverBar(hovered, root.modelData)
            }

            /* press feedback: a quick, slight dip that eases back out (no rubber-band) */
            transformOrigin: Item.Top
            scale: tapMain.pressed && root.mode !== "full" ? 0.97 : 1
            Behavior on scale {
                NumberAnimation {
                    duration: tapMain.pressed ? 110 : 260
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: tapMain.pressed ? Motion.standard : Motion.smooth
                }
            }

            TapHandler {
                id: tapMain
                acceptedButtons: Qt.LeftButton
                onTapped: {
                    if (Island.clickMode && root.mode !== "full" && !(Island.popOn && Island.popKind === "notif"))
                        Island.clickOpen(root.modelData);
                }
            }

            /* click mode: right-click = Do Not Disturb (Focus), like the macOS menu bar */
            TapHandler {
                acceptedButtons: Qt.RightButton
                enabled: Island.clickMode && root.mode !== "full" && !(Island.popOn && Island.popKind === "notif")
                onTapped: NotiServer.dnd = !NotiServer.dnd
            }

            /* click mode: scroll over the island to change the volume */
            WheelHandler {
                enabled: Island.clickMode && root.mode !== "full"
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => {
                    const a = Audio.defaultAudio?.audio;
                    if (a)
                        a.volume = Math.max(0, Math.min(1, a.volume + event.angleDelta.y / 120 * 0.03));
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: isl.r
                topLeftRadius: isl.topR
                topRightRadius: isl.topR
                color: Colors.alpha(Colors.pillBg, Config.cfg.bar.opacity)
                opacity: root.expanded && Island.page === "main" && panel.mac ? 0 : 1
                Behavior on opacity {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Motion.fade
                    }
                }
                border.width: (root.hang || Config.cfg.bar.pureBlack) ? 0 : 1
                border.color: Colors.alpha(Colors.pillFg, 0.08)
                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: "black"
                    shadowOpacity: root.mode === "full" ? 0.55 : root.mode === "pop" ? 0.4 : 0.0
                    shadowBlur: 1
                    shadowVerticalOffset: 10

                    Behavior on shadowOpacity {
                        NumberAnimation {
                            duration: 300
                        }
                    }
                }
            }

            IslandEars {
                anchors.fill: parent
                visible: root.hang
                ear: isl.ear
                fill: Colors.alpha(Colors.pillBg, Config.cfg.bar.opacity)
            }

            ClippingRectangle {
                anchors.fill: parent
                radius: isl.r
                topLeftRadius: isl.topR
                topRightRadius: isl.topR
                color: "transparent"

                Item {
                    id: header
                    width: isl.width
                    height: root.hh
                    y: root.launching ? -root.hh : 0
                    opacity: root.launching ? 0 : 1
                    visible: opacity > 0

                    Behavior on y {
                        SequentialAnimation {
                            PauseAnimation { duration: root.launching ? 0 : 100 }
                            NumberAnimation {
                                duration: root.launching ? 300 : 380
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: root.launching ? Motion.exit : Motion.smooth
                            }
                        }
                    }
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: root.launching ? 0 : 120 }
                            NumberAnimation {
                                duration: root.launching ? 170 : 240
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Motion.fade
                            }
                        }
                    }

                    // middle click: play/pause when a player is open, mute otherwise
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.MiddleButton
                        onClicked: Media.player ? Media.toggle() : Audio.toggleMute()
                    }

                    IdleRow {
                        id: idle
                        barScreen: root.modelData
                        mode: root.mode
                        quiet: root.gameHere
                        offscreen: root.fsHidden
                    }

                    OsdRow {
                        mode: root.mode
                        osdIcon: root.osdIcon
                        osdValue: root.osdValue
                    }
                }

                PopView {
                    mode: root.mode
                    popH: root.popH
                    popW: root.popW
                }

                /* banner gestures (iOS): tap opens the app, swipe up or right-click dismisses */
                MouseArea {
                    width: isl.width
                    height: root.popH
                    enabled: root.mode === "pop" && Island.popKind === "notif"
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    property real startY: 0
                    onPressed: mouse => startY = mouse.y
                    onReleased: mouse => {
                        if (mouse.button === Qt.RightButton || startY - mouse.y > 14)
                            Island.dismissBanner();
                        else if (Math.abs(mouse.y - startY) < 8)
                            Island.activateBanner();
                    }
                }

                IslandPanel {
                    id: panel
                    // the panel owns the whole island, so it sits at the very top and stays there while it fades out
                    readonly property bool takeIn: root.expanded && Island.page === "main"
                    y: takeIn || opacity > 0.01 ? 0 : root.hh
                    x: Math.round((parent.width - width) / 2)
                    shown: root.expanded
                    backdrop: wall
                    bx: Math.round(((root.modelData?.width ?? 0) - panel.width) / 2)
                    by: root.topGap
                    opacity: takeIn ? 1 : 0
                    visible: opacity > 0
                    transformOrigin: Item.Top
                    scale: takeIn ? 1 : 0.94

                    Behavior on y {
                        NumberAnimation {
                            duration: 440
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Motion.smooth
                        }
                    }
                    Behavior on scale {
                        SequentialAnimation {
                            PauseAnimation { duration: panel.takeIn ? 40 : 0 }
                            NumberAnimation {
                                duration: panel.takeIn ? 480 : 150
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: panel.takeIn ? Motion.smooth : Motion.exit
                            }
                        }
                    }
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: panel.takeIn ? 90 : 0 }
                            NumberAnimation {
                                duration: panel.takeIn ? 240 : 100
                                easing.type: Easing.BezierSpline
                                easing.bezierCurve: Motion.fade
                            }
                        }
                    }
                }

                IslandPage {
                    name: "themes"
                    livePage: root.livePage
                    wantPage: root.wantPage
                    hh: root.hh
                    sourceComponent: IslandThemes {
                        Component.onCompleted: focusSearch()
                    }
                }
                IslandPage {
                    name: "walls"
                    livePage: root.livePage
                    wantPage: root.wantPage
                    hh: root.hh
                    sourceComponent: IslandWalls {}
                }
                IslandPage {
                    name: "power"
                    livePage: root.livePage
                    wantPage: root.wantPage
                    hh: root.hh
                    sourceComponent: IslandPower {}
                }
                IslandPage {
                    id: clip
                    name: "clipboard"
                    takeover: true
                    livePage: root.livePage
                    wantPage: root.wantPage
                    hh: root.hh
                    sourceComponent: IslandClipboard {
                        Component.onCompleted: focusInput()
                    }
                }
                IslandPage {
                    id: launcher
                    name: "launcher"
                    takeover: true
                    livePage: root.livePage
                    wantPage: root.wantPage
                    hh: root.hh
                    sourceComponent: IslandLauncher {
                        Component.onCompleted: focusInput()
                    }
                }
            }
        }
    }
}
