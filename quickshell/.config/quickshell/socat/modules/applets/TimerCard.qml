pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs
import qs.settings
import qs.widgets
import qs.modules.Services

/* Control panel card for the countdown and the stopwatch (Timers service).
 * Nothing running: preset buttons + a stopwatch button. Running: the time with its controls.
 * The island shows both as chips while they run. */
Rectangle {
    id: root
    readonly property var presets: [1, 5, 10, 15, 25]

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + 28
    radius: 22
    color: Colors.pillCard2
    border.width: 1
    border.color: Colors.pillLine

    component RoundButton: Rectangle {
        id: rb
        property string iconName
        property string label: ""
        property bool primary: false
        signal clicked

        implicitWidth: label !== "" ? Math.max(34, txt.implicitWidth + 22) : 34
        implicitHeight: 34
        radius: 17
        scale: rbArea.pressed ? 0.92 : 1
        color: rb.primary ? (rbArea.containsMouse ? Qt.lighter(Colors.accent, 1.08) : Colors.accent) : (rbArea.containsMouse ? Colors.pillCircle : Colors.pillCard)

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 100
                easing.type: Easing.OutCubic
            }
        }

        StyledIcon {
            visible: rb.label === ""
            anchors.centerIn: parent
            width: 16
            height: 16
            iconName: rb.iconName || "x"
            tint: rb.primary ? Colors.pillBg : Colors.pillFg
        }
        StyledText {
            id: txt
            visible: rb.label !== ""
            anchors.centerIn: parent
            text: rb.label
            wght: Typography.wEmph
            textSize: Config.cfg.appearance.fontSize - 2
            color: rb.primary ? Colors.pillBg : Colors.pillFg
        }
        MouseArea {
            id: rbArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: rb.clicked()
        }
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 12

        /* nothing running: presets (minutes) + stopwatch */
        RowLayout {
            visible: !Timers.timerOn
            Layout.fillWidth: true
            spacing: 6

            StyledIcon {
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                width: 18
                height: 18
                iconName: "hourglass-medium"
                tint: "#FF9F0A"
            }
            Repeater {
                model: root.presets
                delegate: RoundButton {
                    required property int modelData
                    label: modelData + "m"
                    onClicked: Timers.timerStart(modelData * 60, "")
                }
            }
            Item {
                Layout.fillWidth: true
            }
            RoundButton {
                visible: !Timers.swOn
                iconName: "timer"
                onClicked: Timers.swToggle()
            }
        }

        /* countdown running */
        RowLayout {
            visible: Timers.timerOn
            Layout.fillWidth: true
            spacing: 6

            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                spacing: 0

                StyledText {
                    text: Timers.timerText
                    tabular: true
                    wght: Typography.wStrong
                    textSize: Config.cfg.appearance.fontSize + 8
                    color: Timers.timerLeft <= 10 ? Colors.urgent : "#FF9F0A"
                    opacity: Timers.timerPaused ? 0.55 : 1
                }
                StyledText {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: (Timers.timerLabel !== "" ? Timers.timerLabel + " · " : "") + (Timers.timerPaused ? "Paused" : "of " + Timers.fmt(Timers.timerTotal))
                    color: Colors.pillSubtle
                    textSize: Config.cfg.appearance.fontSize - 2
                }
            }
            RoundButton {
                label: "+1m"
                onClicked: Timers.timerAdd(60)
            }
            RoundButton {
                iconName: Timers.timerPaused ? "play" : "pause"
                primary: true
                onClicked: Timers.timerPauseToggle()
            }
            RoundButton {
                iconName: "x"
                onClicked: Timers.timerCancel()
            }
            RoundButton {
                visible: !Timers.swOn
                iconName: "timer"
                onClicked: Timers.swToggle()
            }
        }

        /* stopwatch running or paused */
        RowLayout {
            visible: Timers.swOn
            Layout.fillWidth: true
            spacing: 6

            StyledIcon {
                Layout.leftMargin: 4
                width: 18
                height: 18
                iconName: "timer"
                tint: "#64D2FF"
            }
            StyledText {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                text: Timers.swText + (Timers.swRunning ? "" : "  · paused")
                tabular: true
                wght: Typography.wEmph
                textSize: Config.cfg.appearance.fontSize + 2
                color: "#64D2FF"
            }
            RoundButton {
                iconName: Timers.swRunning ? "pause" : "play"
                primary: true
                onClicked: Timers.swToggle()
            }
            RoundButton {
                iconName: "arrow-counter-clockwise"
                onClicked: Timers.swReset()
            }
        }
    }
}
