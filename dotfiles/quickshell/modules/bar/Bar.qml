// modules/bar/Bar.qml

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.modules.bar
import qs.modules.control_center
import qs.modules.pomodoro
import qs.modules.wallpaper

PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Math.round(32 * Colors.scale)
    color: Colors.barBg
    exclusionMode: ExclusionMode.Auto

    Item {
        anchors.fill: parent
        anchors.leftMargin: Math.round(5 * Colors.scale)
        anchors.rightMargin: Math.round(5 * Colors.scale)

        //LEFT SIDE
        RowLayout {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter

            Workspaces {}
            WallpaperButton {}
            ScaleButton {
              onClicked: scalePopup.shown = !scalePopup.shown
            }
            PomodoroButton {}
        }
        //CENTER 

        Rectangle {
            id: clockPill
            anchors.centerIn: parent
            implicitWidth: clockText.implicitWidth + Math.round(20 * Colors.scale)
            implicitHeight: clockText.implicitHeight + Math.round(8 * Colors.scale)
            radius: implicitHeight / 2
            color: Colors.surface0
            border.width: Math.max(1, Math.round(1 * Colors.scale))
            border.color: Qt.alpha(Colors.overlay, 0.45)

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["qs", "ipc", "call", "controlCenter", "toggle"])
            }

            Clock {
                id: clockText
                anchors.centerIn: parent
                onClicked: Quickshell.execDetached(["qs", "ipc", "call", "controlCenter", "toggle"])
            }
        }

        //RIGHT SIDE
        RowLayout {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Math.round(10 * Colors.scale)

            Network {}
            Bluetooth {}
            Volume {}
            Battery {}
            SystemTray {}

            Rectangle {
                id: powerPill
                implicitWidth: powerButton.implicitWidth + Math.round(20 * Colors.scale)
                implicitHeight: powerButton.implicitHeight + Math.round(8 * Colors.scale)
                radius: implicitHeight / 2
                color: Colors.surface0
                border.width: Math.max(1, Math.round(1 * Colors.scale))
                border.color: Qt.alpha(Colors.overlay, 0.45)

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: powerMenu.shown = !powerMenu.shown
                }

                PowerMenuButton {
                    id: powerButton
                    anchors.centerIn: parent
                    onClicked: powerMenu.shown = !powerMenu.shown
                }
            }
        }
    }

    PowerMenu {
        id: powerMenu
    }

    ScalePopup {
        id: scalePopup
    }

    PomodoroPopup {}
}

