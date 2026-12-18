import QtQuick
import qs

/* One island page (themes, walls, power, clipboard, launcher), loaded only while it is open.
 * Normal pages sit under the bar row (y = hh); "takeover" pages (launcher, clipboard) slide up
 * over it and own the whole island. */
Loader {
    id: page
    required property string name
    required property string livePage
    required property string wantPage
    property int hh: 40
    property bool takeover: false
    readonly property bool wanted: wantPage === name

    y: takeover ? (wanted || opacity > 0.01 ? 0 : hh) : hh
    x: Math.round((parent.width - width) / 2)
    active: livePage === name
    opacity: wanted ? 1 : 0
    transformOrigin: Item.Top
    scale: wanted ? 1 : (takeover ? 0.96 : 0.94)

    Behavior on y {
        enabled: page.takeover
        NumberAnimation {
            duration: 440
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.smooth
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: page.takeover ? 420 : 380
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Motion.smooth
        }
    }
    Behavior on opacity {
        SequentialAnimation {
            PauseAnimation { duration: page.wanted ? (page.takeover ? 80 : 110) : 0 }
            NumberAnimation {
                duration: page.wanted ? (page.takeover ? 200 : 220) : 100
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Motion.fade
            }
        }
    }
}
