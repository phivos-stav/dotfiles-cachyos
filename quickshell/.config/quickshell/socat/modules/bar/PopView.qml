import Quickshell.Widgets
import QtQuick
import qs
import qs.settings
import qs.widgets
import qs.modules.Services

/* the "pop" island: now-playing track, notification banner or event (Bluetooth, battery, toggles) */
Item {
    id: popView
    required property string mode
    required property int popH
    required property int popW
    width: parent.width
    height: popView.popH
    opacity: popView.mode === "pop" ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        SequentialAnimation {
            PauseAnimation { duration: popView.mode === "pop" ? 140 : 0 }
            NumberAnimation {
                duration: popView.mode === "pop" ? 260 : 140
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.fade
            }
        }
    }

    Item {
        id: popBody
        x: Math.round((parent.width - width) / 2)
        width: popView.popW
        height: parent.height

        ClippingRectangle {
            id: popArt
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 48
            height: 48
            radius: 12
            color: Island.popKind === "event" ? Colors.alpha(Island.eventUrgent ? Colors.urgent : Colors.accent, 0.2) : (Island.popKind === "notif" ? Colors.alpha(Island.bannerUrgent ? Colors.urgent : Colors.accent, 0.16) : Colors.pillCircle)
            scale: popView.mode === "pop" ? 1 : 0.78

            Behavior on scale {
                NumberAnimation {
                    duration: 480
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.smooth
                }
            }

            Image {
                id: popImg
                anchors.fill: parent
                anchors.margins: Island.popKind === "notif" ? 6 : 0
                source: Island.popKind === "track" ? Media.artUrl : (Island.popKind === "notif" ? Island.bannerIcon : "")
                fillMode: Island.popKind === "notif" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 250
                    }
                }
            }
            StyledIcon {
                anchors.centerIn: parent
                width: 22
                height: 22
                visible: popImg.status !== Image.Ready
                iconName: Island.popKind === "event" ? Island.eventIcon : (Island.popKind === "notif" ? "bell" : "music-notes")
                tint: Island.popKind === "event" ? (Island.eventUrgent ? Colors.urgent : Colors.accent) : (Island.popKind === "notif" ? (Island.bannerUrgent ? Colors.urgent : Colors.accent) : Colors.pillMuted)
            }
        }

        Column {
            id: popText
            x: popArt.x + popArt.width + 12 + (popView.mode === "pop" ? 0 : 16)
            width: popEq.x - popArt.x - popArt.width - 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            opacity: popView.mode === "pop" ? 1 : 0

            Behavior on x {
                SequentialAnimation {
                    PauseAnimation { duration: popView.mode === "pop" ? 90 : 0 }
                    NumberAnimation {
                        duration: 480
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Motion.smooth
                    }
                }
            }
            Behavior on opacity {
                SequentialAnimation {
                    PauseAnimation { duration: popView.mode === "pop" ? 180 : 0 }
                    NumberAnimation {
                        duration: 280
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Motion.fade
                    }
                }
            }

            StyledText {
                width: parent.width
                visible: Island.popKind === "notif" && Island.bannerApp !== ""
                text: Island.bannerApp
                wght: Typography.wEmph
                textSize: Config.cfg.appearance.fontSize - 3
                color: Island.bannerUrgent ? Colors.urgent : Colors.accent
                elide: Text.ElideRight
            }
            StyledText {
                width: parent.width
                text: Island.popKind === "event" ? Island.eventTitle : (Island.popKind === "notif" ? Island.bannerTitle : Media.title)
                wght: Typography.wEmph
                textSize: Config.cfg.appearance.fontSize + 1
                color: Colors.pillFg
                elide: Text.ElideRight
            }
            StyledText {
                width: parent.width
                visible: text !== ""
                text: Island.popKind === "event" ? Island.eventSub : (Island.popKind === "notif" ? Island.bannerBody : Media.artist)
                color: Colors.pillSubtle
                textSize: Config.cfg.appearance.fontSize - 1
                elide: Text.ElideRight
            }
        }

        Eq {
            id: popEq
            x: parent.width - width - 18
            anchors.verticalCenter: parent.verticalCenter
            visible: Island.popKind === "track"
            scale: popView.mode === "pop" ? 1 : 0.7
            opacity: popView.mode === "pop" ? 1 : 0

            Behavior on scale {
                SequentialAnimation {
                    PauseAnimation { duration: popView.mode === "pop" ? 200 : 0 }
                    NumberAnimation {
                        duration: 420
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Motion.smooth
                    }
                }
            }
            Behavior on opacity {
                SequentialAnimation {
                    PauseAnimation { duration: popView.mode === "pop" ? 220 : 0 }
                    NumberAnimation {
                        duration: 240
                    }
                }
            }
        }
    }
}
