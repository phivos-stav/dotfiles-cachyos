pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Layouts
import qs
import qs.settings
import qs.widgets
import qs.modules.Services

/* System tray (StatusNotifierItem) card for the control panel: Discord, Steam, Solaar, nm-applet...
 * Left click activates, middle click is the secondary action, right click (or left on menu-only items)
 * opens the app's menu. The island is pinned open while a menu shows, since the menu is a popup
 * outside it and moving into it would otherwise count as leaving the island. */
Rectangle {
    id: root
    readonly property var items: SystemTray.items.values.filter(i => i.status !== Status.Passive)

    visible: items.length > 0
    Layout.fillWidth: true
    implicitHeight: flow.implicitHeight + 24
    radius: 22
    color: Colors.pillCard2
    border.width: 1
    border.color: Colors.pillLine

    Flow {
        id: flow
        anchors.fill: parent
        anchors.margins: 12
        spacing: 6

        Repeater {
            model: root.items

            delegate: Rectangle {
                id: slot
                required property SystemTrayItem modelData
                width: 34
                height: 34
                radius: 17
                color: area.containsMouse || menu.visible ? Colors.pillCircle : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: 140
                    }
                }

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 20
                    source: {
                        const icon = slot.modelData.icon;
                        // some apps send "name?path=/dir": Quickshell's image provider handles names, not that suffix
                        if (icon.includes("?path=")) {
                            const [name, path] = icon.split("?path=");
                            return Qt.resolvedUrl(path + "/" + name.slice(name.lastIndexOf("/") + 1));
                        }
                        return icon;
                    }
                }

                QsMenuAnchor {
                    id: menu
                    menu: slot.modelData.menu
                    anchor.item: slot
                    anchor.edges: Edges.Bottom
                    anchor.gravity: Edges.Bottom
                    onVisibleChanged: Island.pinned = visible
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    onClicked: mouse => {
                        const it = slot.modelData;
                        if (mouse.button === Qt.MiddleButton)
                            it.secondaryActivate();
                        else if (mouse.button === Qt.RightButton || it.onlyMenu)
                            it.hasMenu && menu.open();
                        else
                            it.activate();
                    }
                    onWheel: wheel => slot.modelData.scroll(wheel.angleDelta.y / 120, false)
                }

                Component.onDestruction: if (menu.visible) Island.pinned = false
            }
        }
    }
}
