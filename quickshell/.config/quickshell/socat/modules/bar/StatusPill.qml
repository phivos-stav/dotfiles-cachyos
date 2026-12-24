import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower
import QtQuick
import qs
import qs.settings
import qs.widgets
import qs.modules.Services

/* Top-right status capsule on every screen: laptop battery % and wireless mouse battery %
 * (the G502 shows up in UPower through the kernel's hidpp driver). Same pill look as the island.
 * Lives on the Top layer, so fullscreen windows cover it. Click opens the control panel. */
Variants {
    model: Quickshell.screens
    delegate: PanelWindow {
        id: win
        required property ShellScreen modelData

        readonly property var laptop: UPower.displayDevice
        readonly property bool hasLaptop: laptop.isLaptopBattery
        readonly property bool charging: laptop.state === UPowerDeviceState.Charging || laptop.state === UPowerDeviceState.PendingCharge
        readonly property bool full: laptop.state === UPowerDeviceState.FullyCharged
        readonly property int lapPct: Math.round(laptop.percentage * 100)

        readonly property var mouse: UPower.devices.values.find(d => d.type === UPowerDeviceType.Mouse && d.isPresent) ?? null
        readonly property int mousePct: mouse ? Math.round(mouse.percentage * 100) : -1
        readonly property bool mouseCharging: mouse !== null && mouse.state === UPowerDeviceState.Charging

        function batteryIcon(p, chg) {
            if (chg)
                return "battery-charging";
            return p <= 15 ? "battery-warning" : p <= 40 ? "battery-low" : p <= 65 ? "battery-medium" : p <= 85 ? "battery-high" : "battery-full";
        }
        function tone(p, chg) {
            return chg ? Colors.ok : p <= 15 ? Colors.urgent : p <= 25 ? Colors.warn : Colors.pillFg;
        }

        screen: modelData
        // hidden on auto-hide (burn-in) screens, like the bar
        readonly property bool autoHideHere: Config.cfg.bar.autoHideScreens !== "" && new RegExp(Config.cfg.bar.autoHideScreens).test((modelData?.model ?? "") + " " + modelData?.name)
        visible: (hasLaptop || mouse !== null) && !autoHideHere
        anchors.top: true
        anchors.right: true
        margins.top: Config.cfg.bar.margin
        margins.right: Config.cfg.bar.margin
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "qs-status"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        implicitHeight: Config.cfg.bar.height
        implicitWidth: Math.ceil(row.implicitWidth) + 28

        Rectangle {
            id: pill
            anchors.fill: parent
            radius: height / 2
            color: Colors.alpha(Colors.pillBg, Config.cfg.bar.opacity)
            border.width: Config.cfg.bar.pureBlack ? 0 : 1
            border.color: Colors.alpha(Colors.pillFg, 0.08)
            scale: tap.pressed ? 0.96 : 1

            Behavior on scale {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.smooth
                }
            }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 12

                Row {
                    visible: win.hasLaptop
                    spacing: 5
                    anchors.verticalCenter: parent.verticalCenter

                    StyledIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        iconName: win.batteryIcon(win.lapPct, win.charging)
                        tint: win.tone(win.lapPct, win.charging)
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: win.lapPct + "%"
                        tabular: true
                        wght: Typography.wEmph
                        textSize: Config.cfg.appearance.fontSize - 1
                        color: win.tone(win.lapPct, win.charging)
                    }
                }

                Rectangle {
                    visible: win.hasLaptop && win.mouse !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 14
                    color: Colors.alpha(Colors.pillFg, 0.15)
                }

                Row {
                    visible: win.mouse !== null
                    spacing: 5
                    anchors.verticalCenter: parent.verticalCenter

                    StyledIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 15
                        height: 15
                        iconName: "mouse"
                        tint: win.tone(win.mousePct, win.mouseCharging)
                    }
                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (win.mouseCharging ? "⚡" : "") + win.mousePct + "%"
                        tabular: true
                        wght: Typography.wEmph
                        textSize: Config.cfg.appearance.fontSize - 1
                        color: win.tone(win.mousePct, win.mouseCharging)
                    }
                }
            }

            HoverHandler {
                id: hov
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                id: tap
                onTapped: Island.togglePage("main", win.modelData)
            }
        }
    }
}
