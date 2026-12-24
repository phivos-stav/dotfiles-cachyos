import QtQuick
import qs
import qs.modules.Services

Item {
    id: eq
    property bool live: true // false: no bars at all, so nothing animates or repaints
    property bool paused: false // off-screen: keep the width, stop the movement
    implicitWidth: row.implicitWidth
    implicitHeight: 16

    Row {
        id: row
        spacing: 3
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: eq.live ? Cava.levels.length : 0

            Rectangle {
                required property int index
                width: 3
                height: 4 + (eq.paused ? 0 : Math.min(Cava.levels[index] ?? 0, 1) * 12)
                radius: 1.5
                anchors.verticalCenter: parent.verticalCenter
                color: Cava.active ? Colors.accent : Colors.alpha(Colors.accent, 0.45)

                // no tween on height: it repainted every bar at the full refresh rate (31% vs 10% CPU)
                Behavior on color {
                    ColorAnimation {
                        duration: 200
                    }
                }
            }
        }
    }
}
