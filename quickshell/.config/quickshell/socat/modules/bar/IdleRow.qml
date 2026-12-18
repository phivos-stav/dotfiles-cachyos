import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Shapes
import qs
import qs.settings
import qs.widgets
import qs.modules.Services
import qs.modules.notifications

/* The idle island row: workspaces, clock and the live activities that trail it. */
Item {
    id: row
    required property ShellScreen barScreen
    required property string mode
    property int pad: 14
    property int eqInset: 10
    // gap between the clock and the equalizer (config: bar.eqOffset)
    property int eqNudge: Config.cfg.bar.eqOffset
    readonly property int wsGap: ws.targetWidth > 0 ? 10 : 0
    // settled width of everything in the row: Bar.qml sizes the idle island from it
    readonly property real contentW: ws.targetWidth + wsGap + timeBox.targetWidth + artChip.width + eqNudge + eq.implicitWidth + acts.totalW
    anchors.fill: parent
    opacity: row.mode === "osd" || row.mode === "pop" ? 0 : 1
    visible: opacity > 0

    Behavior on opacity {
        NumberAnimation {
            duration: 180
        }
    }

    Row {
        id: leftRow
        x: Math.round((row.width - row.contentW) / 2)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Ws {
            id: ws
            barScreen: row.barScreen
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Item {
        id: timeBox
        // the clock stays centred: whatever sits on one side (game pad, unread badge) is mirrored as margin on the other
        readonly property real badgeW: NotiServer.unread > 0 ? Math.max(14, Math.ceil(badgeText.implicitWidth) + 8) : 0
        readonly property real targetM: Math.max(Toggles.gameMode ? 18 : 0, NotiServer.unread > 0 ? badgeW + 6 : 0)
        readonly property real targetWidth: Math.ceil(clock.implicitWidth) + targetM * 2
        property real m: targetM
        width: Math.ceil(clock.implicitWidth) + m * 2

        Behavior on m {
            NumberAnimation {
                duration: 180
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.smooth
            }
        }

        height: clock.implicitHeight
        anchors.verticalCenter: parent.verticalCenter
        x: leftRow.x + ws.targetWidth + row.wsGap

        Date {
            id: clock
            x: timeBox.m
            anchors.verticalCenter: parent.verticalCenter
        }
        StyledIcon {
            visible: Toggles.gameMode
            anchors.right: clock.left
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: 12
            iconName: "game-controller"
            tint: Colors.accent
        }
        /* unread notifications: count badge (9+ past nine) */
        Rectangle {
            visible: NotiServer.unread > 0
            anchors.left: clock.right
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: timeBox.badgeW
            height: 14
            radius: 7
            color: Colors.accent

            StyledText {
                id: badgeText
                anchors.centerIn: parent
                text: NotiServer.unread > 9 ? "9+" : NotiServer.unread
                tabular: true
                wght: Typography.wStrong
                textSize: Config.cfg.appearance.fontSize - 5
                color: Colors.pillBg
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: row.pad + row.eqInset
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        opacity: row.mode === "full" && Island.page !== "main" && Island.page !== "launcher" ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 180
            }
        }

        Repeater {
            model: [
                {
                    page: "main",
                    icon: "caret-left"
                }
            ]

            delegate: Rectangle {
                id: pbtn
                required property var modelData
                readonly property bool on: Island.page === modelData.page
                width: 26
                height: 26
                radius: 13
                color: on ? Colors.accent : (pm.containsMouse ? Colors.pillCircle : Colors.pillCard2)

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }
                }

                StyledIcon {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    iconName: pbtn.modelData.icon
                    fill: pbtn.on
                    tint: pbtn.on ? Colors.pillBg : Colors.pillFg
                }
                MouseArea {
                    id: pm
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Island.page = "main"
                }
            }
        }
    }

    /* live activity: album art while something plays (iOS compact music activity) */
    ActChip {
        id: artChip
        x: timeBox.x + timeBox.width
        anchors.verticalCenter: parent.verticalCenter
        on: Config.cfg.island.activities && Media.playing && Media.title !== ""
        natural: 18

        ClippingRectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            radius: 5
            color: Colors.pillCircle

            Image {
                anchors.fill: parent
                source: Media.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                sourceSize: Qt.size(36, 36)
            }
            StyledIcon {
                anchors.centerIn: parent
                visible: Media.artUrl === ""
                width: 10
                height: 10
                iconName: "music-notes"
                tint: Colors.pillMuted
            }
        }
    }

    Eq {
        id: eq
        x: artChip.x + artChip.width + row.eqNudge
        anchors.verticalCenter: parent.verticalCenter
    }

    /* live activities that trail the equalizer: timer, recording, Do Not Disturb */
    Row {
        id: acts
        x: eq.x + eq.implicitWidth
        anchors.verticalCenter: parent.verticalCenter
        readonly property real totalW: pomoChip.width + timerChip.width + swChip.width + recChip.width + busyChip.width + privacyChip.width + dndChip.width

        /* Pomodoro: brain while focusing, coffee on a break */
        ActChip {
            id: pomoChip
            on: Config.cfg.island.activities && Pomodoro.running
            natural: pomoRow.implicitWidth

            Row {
                id: pomoRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                readonly property color tint: Pomodoro.phase === "focus" ? "#FF6B5A" : "#4CD97B"

                StyledIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    iconName: Pomodoro.phase === "focus" ? "brain" : "coffee"
                    fill: true
                    tint: pomoRow.tint
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Pomodoro.text
                    tabular: true
                    wght: Typography.wEmph
                    textSize: Config.cfg.appearance.fontSize - 2
                    color: pomoRow.tint
                }
            }
        }

        /* countdown: a ring that empties as the time runs out, then the time left.
         * Orange; red for the last 10 s; dimmed while paused. */
        ActChip {
            id: timerChip
            on: Config.cfg.island.activities && Timers.timerOn
            natural: timerRow.implicitWidth

            Row {
                id: timerRow
                readonly property color tint: Timers.timerLeft <= 10 ? Colors.urgent : "#FF9F0A"
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                opacity: Timers.timerPaused ? 0.5 : 1

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }

                Shape {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 13
                    height: 13
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: Colors.alpha(timerRow.tint, 0.25)
                        strokeWidth: 2
                        PathAngleArc {
                            centerX: 6.5
                            centerY: 6.5
                            radiusX: 5.5
                            radiusY: 5.5
                            startAngle: 0
                            sweepAngle: 360
                        }
                    }
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: timerRow.tint
                        strokeWidth: 2
                        capStyle: ShapePath.RoundCap
                        PathAngleArc {
                            centerX: 6.5
                            centerY: 6.5
                            radiusX: 5.5
                            radiusY: 5.5
                            startAngle: -90
                            sweepAngle: 360 * Timers.timerProgress
                        }
                    }
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Timers.timerText
                    tabular: true
                    wght: Typography.wEmph
                    textSize: Config.cfg.appearance.fontSize - 2
                    color: timerRow.tint
                }
            }
        }

        /* stopwatch: elapsed time, dimmed while paused */
        ActChip {
            id: swChip
            on: Config.cfg.island.activities && Timers.swOn
            natural: swRow.implicitWidth

            Row {
                id: swRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                opacity: Timers.swRunning ? 1 : 0.5

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }

                StyledIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    iconName: "timer"
                    tint: "#64D2FF"
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Timers.swText
                    tabular: true
                    wght: Typography.wEmph
                    textSize: Config.cfg.appearance.fontSize - 2
                    color: "#64D2FF"
                }
            }
        }

        ActChip {
            id: recChip
            on: Config.cfg.island.activities && Toggles.recording
            natural: 8

            Rectangle {
                id: recDot
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 8
                radius: 4
                color: "#FF453A"

                SequentialAnimation on opacity {
                    running: recChip.on
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.35; duration: 700; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
                }
            }
        }

        /* busy: a long job wrapped with `busy <command>` (or shell-do activity-start/stop) is running */
        ActChip {
            id: busyChip
            on: Config.cfg.island.activities && (Toggles.jobs?.length ?? 0) > 0
            natural: busyRow.implicitWidth

            Row {
                id: busyRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                StyledIcon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    iconName: "circle-notch"
                    tint: Colors.accent

                    RotationAnimation on rotation {
                        running: busyChip.on
                        from: 0
                        to: 360
                        duration: 900
                        loops: Animation.Infinite
                    }
                }
                StyledText {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 90)
                    elide: Text.ElideRight
                    text: (Toggles.jobs?.length ?? 0) > 1 ? Toggles.jobs.length + " jobs" : (Toggles.jobs?.[0] ?? "")
                    wght: Typography.wEmph
                    textSize: Config.cfg.appearance.fontSize - 2
                    color: Colors.pillFg
                }
            }
        }

        /* privacy: something is recording the microphone (orange) or using the camera (green) */
        ActChip {
            id: privacyChip
            on: Privacy.active
            natural: privRow.implicitWidth

            Row {
                id: privRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3

                StyledIcon {
                    visible: Privacy.micInUse
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    iconName: "microphone"
                    tint: "#FF9F0A"
                }
                StyledIcon {
                    visible: Privacy.cameraInUse
                    anchors.verticalCenter: parent.verticalCenter
                    width: 12
                    height: 12
                    iconName: "video-camera"
                    tint: "#30D158"
                }
            }
        }

        ActChip {
            id: dndChip
            on: Config.cfg.island.activities && NotiServer.dnd
            natural: 12

            StyledIcon {
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 12
                iconName: "moon"
                tint: "#7D7AFF"
            }
        }
    }

}
