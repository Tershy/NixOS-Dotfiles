// modules/bar/PomodoroButton.qml

import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.pomodoro

Rectangle {
    id: root

    implicitWidth: row.implicitWidth + (PomodoroState.isActiveOrPaused ? Math.round(12 * Colors.scale) : Math.round(10 * Colors.scale))
    implicitHeight: Math.round(28 * Colors.scale)
    radius: Math.round(6 * Colors.scale)
    color: PomodoroState.running
        ? Qt.alpha(Colors.sky, 0.16)
        : (area.containsMouse ? Colors.surface0 : "transparent")
    Behavior on color { ColorAnimation { duration: Motion.fast } }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Math.round(5 * Colors.scale)

        Text {
            text: "󱎫"
            font.family: "Maple Mono NF"
            font.pixelSize: Math.round(14 * Colors.scale)
            color: PomodoroState.running ? Colors.sky : Colors.text
        }

        Text {
            visible: PomodoroState.isActiveOrPaused
            text: PomodoroState.formattedTime
            font.family: "Maple Mono NF"
            font.pixelSize: Math.round(12 * Colors.scale)
            font.weight: 600
            color: PomodoroState.running ? Colors.sky : Colors.subtext0
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: PomodoroState.togglePopup()
    }
}
