// modules/bar/Clock.qml

import QtQuick
import Quickshell
import qs.config

Item {
    id: root

    signal clicked

    implicitWidth: clockText.implicitWidth
    implicitHeight: clockText.implicitHeight

    Text {
        id: clockText
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "hh:mm")
        color: Colors.text

        font {
            family: "Maple Mono NF"
            weight: 650
            letterSpacing: 0
            pixelSize: Math.round(13 * Colors.scale)
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
