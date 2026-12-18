import QtQuick
import QtQuick.Shapes

/* inverted corners: make a notch glued to the top edge melt into the screen (only used when the bar hangs).
 * Fixed-size shapes pinned to the island edges, so the paths are never rebuilt while it animates. */
Item {
    id: ears
    property real ear: 10
    property color fill: "black"

    Shape {
        x: -ears.ear
        y: 0
        width: ears.ear + 1
        height: ears.ear
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: ears.fill
            startX: 0
            startY: 0
            PathLine { x: ears.ear + 1; y: 0 }
            PathLine { x: ears.ear + 1; y: ears.ear }
            PathLine { x: ears.ear; y: ears.ear }
            PathArc {
                x: 0
                y: 0
                radiusX: ears.ear
                radiusY: ears.ear
                direction: PathArc.Counterclockwise
            }
        }
    }

    Shape {
        x: ears.width - 1
        y: 0
        width: ears.ear + 1
        height: ears.ear
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: ears.fill
            startX: ears.ear + 1
            startY: 0
            PathLine { x: 0; y: 0 }
            PathLine { x: 0; y: ears.ear }
            PathLine { x: 1; y: ears.ear }
            PathArc {
                x: ears.ear + 1
                y: 0
                radiusX: ears.ear
                radiusY: ears.ear
                direction: PathArc.Clockwise
            }
        }
    }
}
