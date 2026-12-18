import QtQuick
import QtQuick.Layouts
import qs
import qs.settings
import qs.widgets

/* volume / brightness OSD shown in the island */
RowLayout {
    id: osd
    required property string mode
    required property string osdIcon
    required property real osdValue
    anchors.fill: parent
    anchors.leftMargin: 16
    anchors.rightMargin: 16
    spacing: 10
    opacity: osd.mode === "osd" ? 1 : 0
    visible: opacity > 0

    Behavior on opacity {
        NumberAnimation {
            duration: 180
        }
    }

    StyledIcon {
        iconName: osd.osdIcon
        tint: Colors.accent
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 8
        radius: 4
        color: Colors.pillTrack

        Rectangle {
            width: Math.max(parent.height, parent.width * osd.osdValue)
            height: parent.height
            radius: 4
            color: Colors.accent

            Behavior on width {
                NumberAnimation {
                    duration: 80
                }
            }
        }
    }
    StyledText {
        Layout.preferredWidth: 34
        horizontalAlignment: Text.AlignRight
        text: Math.round(osd.osdValue * 100) + "%"
        color: Colors.pillFg
        textSize: Config.cfg.appearance.fontSize - 1
        font.features: {
        "tnum": 1,
        "calt": 1,
        "kern": 1
    }
    }
}
