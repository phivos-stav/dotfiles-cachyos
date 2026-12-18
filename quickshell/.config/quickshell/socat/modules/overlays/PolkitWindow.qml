import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Polkit
import QtQuick
import QtQuick.Effects
import qs
import qs.settings
import qs.widgets
import qs.modules.Services

/* Polkit authentication agent: the password prompt for anything that asks for admin rights through
 * polkit (pkexec, GParted, mounting drives in Thunar, systemd units from GUIs...). socat registers
 * itself as the session's agent, so no hyprpolkitagent / polkit-gnome is needed (and none may run
 * next to it: only one agent can be registered per session).
 * Dims the focused screen and shows a card in the island's style; Esc or Cancel refuses. */
Scope {
    id: root

    PolkitAgent {
        id: agent
    }

    readonly property var flow: agent.flow
    readonly property bool shown: agent.isActive && flow !== null

    PanelWindow {
        id: win
        visible: root.shown || fade.running
        screen: Compositor.focusedScreen
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-polkit"
        WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            id: dim
            anchors.fill: parent
            color: "#000000"
            opacity: root.shown ? 0.45 : 0

            Behavior on opacity {
                NumberAnimation {
                    id: fade
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.fade
                }
            }
        }

        // click outside the card does nothing (a stray click must not cancel a prompt you're typing into)
        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: 400
            height: col.implicitHeight + 48
            radius: 34
            color: Colors.alpha(Colors.pillBg, 0.97)
            border.width: 1
            border.color: Colors.alpha(Colors.pillFg, 0.08)
            opacity: root.shown ? 1 : 0
            scale: root.shown ? 1 : 0.92

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.fade
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 380
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.smooth
                }
            }

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowOpacity: 0.5
                shadowBlur: 1
                shadowVerticalOffset: 10
            }

            transform: Translate {
                id: shake
                x: 0
            }
            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: shake; property: "x"; to: -10; duration: 50 }
                NumberAnimation { target: shake; property: "x"; to: 10; duration: 70 }
                NumberAnimation { target: shake; property: "x"; to: -6; duration: 60 }
                NumberAnimation { target: shake; property: "x"; to: 0; duration: 50 }
            }

            Column {
                id: col
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 24
                spacing: 14

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 52
                    height: 52
                    radius: 16
                    color: Colors.alpha(Colors.accent, 0.16)

                    StyledIcon {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        iconName: "lock-key"
                        tint: Colors.accent
                    }
                }

                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "Authentication required"
                    wght: Typography.wStrong
                    textSize: Config.cfg.appearance.fontSize + 2
                    color: Colors.pillFg
                }

                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: root.flow?.message ?? ""
                    color: Colors.pillSubtle
                    textSize: Config.cfg.appearance.fontSize - 1
                }

                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: text !== ""
                    elide: Text.ElideMiddle
                    text: root.flow?.actionId ?? ""
                    color: Colors.pillMuted
                    textSize: Config.cfg.appearance.fontSize - 4
                }

                /* password field */
                Rectangle {
                    width: parent.width
                    height: 44
                    radius: 22
                    color: Colors.pillCard
                    border.width: 1
                    border.color: input.activeFocus ? Colors.alpha(Colors.accent, 0.6) : Colors.pillLine

                    TextInput {
                        id: input
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 18
                        verticalAlignment: TextInput.AlignVCenter
                        color: Colors.pillFg
                        selectionColor: Colors.accent
                        font.family: Typography.family
                        font.pixelSize: Typography.fs(Config.cfg.appearance.fontSize)
                        echoMode: root.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        passwordCharacter: "●"
                        enabled: root.flow?.isResponseRequired ?? false
                        focus: root.shown
                        clip: true

                        Keys.onReturnPressed: root.submit()
                        Keys.onEnterPressed: root.submit()
                        Keys.onEscapePressed: root.cancel()

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: input.text === ""
                            text: (root.flow?.inputPrompt ?? "").replace(/:\s*$/, "") || "Password"
                            color: Colors.pillMuted
                        }
                    }
                }

                StyledText {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    text: root.flow?.failed ? "Wrong password, try again" : (root.flow?.supplementaryMessage ?? "")
                    color: root.flow?.failed || root.flow?.supplementaryIsError ? Colors.urgent : Colors.pillSubtle
                    textSize: Config.cfg.appearance.fontSize - 2
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10

                    Repeater {
                        model: [
                            {
                                label: "Cancel",
                                primary: false
                            },
                            {
                                label: "Authenticate",
                                primary: true
                            }
                        ]

                        delegate: Rectangle {
                            id: btn
                            required property var modelData
                            width: 168
                            height: 40
                            radius: 20
                            color: modelData.primary ? (btnArea.containsMouse ? Qt.lighter(Colors.accent, 1.1) : Colors.accent) : (btnArea.containsMouse ? Colors.pillCircle : Colors.pillCard2)

                            StyledText {
                                anchors.centerIn: parent
                                text: btn.modelData.label
                                wght: Typography.wEmph
                                color: btn.modelData.primary ? Colors.pillBg : Colors.pillFg
                            }
                            MouseArea {
                                id: btnArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: btn.modelData.primary ? root.submit() : root.cancel()
                            }
                        }
                    }
                }
            }
        }
    }

    function submit() {
        if (!flow || !flow.isResponseRequired)
            return;
        flow.submit(input.text);
        input.text = "";
    }

    function cancel() {
        input.text = "";
        if (flow)
            flow.cancelAuthenticationRequest();
    }

    Connections {
        target: root.flow
        ignoreUnknownSignals: true
        function onAuthenticationFailed() {
            input.text = "";
            shakeAnim.restart();
        }
    }

    onShownChanged: {
        input.text = "";
        if (shown)
            input.forceActiveFocus();
    }
}
