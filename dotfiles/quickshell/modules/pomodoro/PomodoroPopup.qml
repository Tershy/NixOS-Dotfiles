// modules/pomodoro/PomodoroPopup.qml

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.modules.pomodoro

PanelWindow {
    id: root

    visible: PomodoroState.popupVisible || card.opacity > 0

    anchors {
        top: true
        left: true
    }
    margins {
        top: Math.round(40 * Colors.scale)
        left: Math.round(12 * Colors.scale)
    }

    implicitWidth: Math.round(280 * Colors.scale)
    implicitHeight: contentCol.implicitHeight + Math.round(28 * Colors.scale)

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-pomodoro"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    HyprlandFocusGrab {
        active: PomodoroState.popupVisible
        onCleared: PomodoroState.popupVisible = false
    }

    function applyCustomMinutes() {
        const val = parseInt(customInput.text.trim());
        if (!isNaN(val) && val >= 1) {
            PomodoroState.setDurationMinutes(val);
            customInput.text = "";
            customInput.focus = false;
        }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        color: Colors.surface0
        radius: Math.round(12 * Colors.scale)
        border.color: Colors.overlay
        border.width: 1
        opacity: PomodoroState.popupVisible ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Motion.normal
                easing.type: Motion.easeOut
            }
        }

        Keys.onEscapePressed: PomodoroState.popupVisible = false

        ColumnLayout {
            id: contentCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Math.round(14 * Colors.scale)
            }
            spacing: Math.round(12 * Colors.scale)

            // ── Header ────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: "Pomodoro"
                    color: Colors.text
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.weight: Font.DemiBold
                    font.family: "Maple Mono NF"
                }

                Text {
                    text: PomodoroState.running ? "Running" : (PomodoroState.remainingSeconds === 0 ? "Done" : "Ready")
                    color: PomodoroState.running ? Colors.sky : Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }
            }

            // ── Countdown & Progress Bar ──────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Math.round(8 * Colors.scale)

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: PomodoroState.formattedTime
                    color: PomodoroState.remainingSeconds === 0 ? Colors.green : Colors.text
                    font.pixelSize: Math.round(32 * Colors.scale)
                    font.weight: Font.Bold
                    font.family: "Maple Mono NF"
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.max(3, Math.round(4 * Colors.scale))
                    radius: implicitHeight / 2
                    color: Colors.surface1

                    Rectangle {
                        width: parent.width * PomodoroState.progress
                        height: parent.height
                        radius: parent.radius
                        color: PomodoroState.remainingSeconds === 0 ? Colors.green : Colors.sky
                        Behavior on width {
                            NumberAnimation { duration: Motion.fast }
                        }
                    }
                }
            }

            // ── Start/Pause & Reset ───────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: Math.round(8 * Colors.scale)

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(30 * Colors.scale)
                    radius: Math.round(7 * Colors.scale)
                    color: PomodoroState.running
                        ? (playArea.containsMouse ? Colors.orange : Colors.surface1)
                        : (playArea.containsMouse ? Colors.sky : Qt.alpha(Colors.sky, 0.85))
                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                    Text {
                        anchors.centerIn: parent
                        text: PomodoroState.running ? "Pause" : "Start"
                        color: PomodoroState.running && !playArea.containsMouse ? Colors.text : Colors.base
                        font.pixelSize: Math.round(12 * Colors.scale)
                        font.weight: Font.DemiBold
                        font.family: "Maple Mono NF"
                    }

                    MouseArea {
                        id: playArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PomodoroState.toggleRunning()
                    }
                }

                Rectangle {
                    implicitWidth: Math.round(68 * Colors.scale)
                    implicitHeight: Math.round(30 * Colors.scale)
                    radius: Math.round(7 * Colors.scale)
                    color: resetArea.containsMouse ? Colors.overlay : Colors.surface1
                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                    Text {
                        anchors.centerIn: parent
                        text: "Reset"
                        color: Colors.text
                        font.pixelSize: Math.round(12 * Colors.scale)
                        font.family: "Maple Mono NF"
                    }

                    MouseArea {
                        id: resetArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: PomodoroState.reset()
                    }
                }
            }

            // ── Preset Timers ─────────────────────────────────────
            GridLayout {
                Layout.fillWidth: true
                columns: 3
                rowSpacing: Math.round(6 * Colors.scale)
                columnSpacing: Math.round(6 * Colors.scale)

                Repeater {
                    model: PomodoroState.presets

                    delegate: Rectangle {
                        required property int modelData
                        property bool active: PomodoroState.totalSeconds === modelData * 60

                        Layout.fillWidth: true
                        implicitHeight: Math.round(26 * Colors.scale)
                        radius: Math.round(6 * Colors.scale)
                        color: active
                            ? Colors.sky
                            : (presetArea.containsMouse ? Colors.overlay : Colors.surface1)
                        Behavior on color { ColorAnimation { duration: Motion.fast } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData + "m"
                            color: active ? Colors.base : Colors.text
                            font.pixelSize: Math.round(11 * Colors.scale)
                            font.weight: active ? Font.Bold : Font.Normal
                            font.family: "Maple Mono NF"
                        }

                        MouseArea {
                            id: presetArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: PomodoroState.setDurationMinutes(modelData)
                        }
                    }
                }
            }

            // ── Custom Duration Input ─────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: Math.round(6 * Colors.scale)

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * Colors.scale)
                    radius: Math.round(6 * Colors.scale)
                    color: Colors.surface1
                    border.width: 1
                    border.color: customInput.activeFocus ? Colors.sky : Colors.overlay

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: Math.round(8 * Colors.scale)
                        verticalAlignment: Text.AlignVCenter
                        text: "Custom (min)…"
                        color: Colors.subtext0
                        font.pixelSize: Math.round(11 * Colors.scale)
                        font.family: "Maple Mono NF"
                        visible: customInput.text === ""
                    }

                    TextInput {
                        id: customInput
                        anchors.fill: parent
                        anchors.leftMargin: Math.round(8 * Colors.scale)
                        anchors.rightMargin: Math.round(8 * Colors.scale)
                        verticalAlignment: TextInput.AlignVCenter
                        color: Colors.text
                        font.pixelSize: Math.round(11 * Colors.scale)
                        font.family: "Maple Mono NF"
                        validator: IntValidator { bottom: 1; top: 180 }
                        clip: true
                        onAccepted: root.applyCustomMinutes()
                    }
                }

                Rectangle {
                    implicitWidth: Math.round(48 * Colors.scale)
                    implicitHeight: Math.round(28 * Colors.scale)
                    radius: Math.round(6 * Colors.scale)
                    color: setArea.containsMouse ? Colors.sky : Colors.surface1
                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                    Text {
                        anchors.centerIn: parent
                        text: "Set"
                        color: setArea.containsMouse ? Colors.base : Colors.text
                        font.pixelSize: Math.round(11 * Colors.scale)
                        font.weight: Font.DemiBold
                        font.family: "Maple Mono NF"
                    }

                    MouseArea {
                        id: setArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.applyCustomMinutes()
                    }
                }
            }
        }
    }
}
