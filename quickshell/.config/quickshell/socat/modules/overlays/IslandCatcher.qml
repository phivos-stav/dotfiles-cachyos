import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.Services

/* Click anywhere off the island to close it, whatever page is open
 * (launcher, control panel, power, clipboard, themes, wallpapers).
 * Stays mapped all the time with an empty input mask while the island is closed:
 * it is created before Bar in shell.qml so it stacks under the bar, and
 * mapping it only on open would put it above the island and eat its clicks. */
Variants {
    model: Quickshell.screens
    delegate: PanelWindow {
        id: root
        required property ShellScreen modelData

        screen: modelData
        anchors {
            top: true
            left: true
            bottom: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        aboveWindows: true
        WlrLayershell.namespace: "qs-island-catcher"
        WlrLayershell.layer: WlrLayer.Overlay // same layer as the bar (it stays under it by creation order); also works over fullscreen windows
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        mask: Region {
            width: Island.open ? root.width : 0
            height: Island.open ? root.height : 0
        }

        MouseArea {
            anchors.fill: parent
            enabled: Island.open
            acceptedButtons: Qt.AllButtons
            onPressed: Island.dismiss()
        }
    }
}
