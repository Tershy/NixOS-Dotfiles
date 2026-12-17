// modules/bar/Workspaces.qml

import QtQuick
import Quickshell.Hyprland
import qs.config

Row {
    id: wsRow
    spacing: Math.round(7 * Colors.scale) // The Row natively manages the spacing between visible items

    Repeater {
        model: 10 // Pre-allocate up to 10 workspaces. Adjust if you use more.

        Item {
            id: wsWrapper
            required property int index
            property int wsId: index + 1

            // Constantly check if this specific workspace ID currently exists in Hyprland
            property var ws: Hyprland.workspaces.values.find(w => w.id === wsId)

            property bool isActive: Hyprland.focusedWorkspace?.id === wsId
            property bool exists: ws !== undefined

            // The Roll-out Magic:
            // If the workspace exists, target the full width. If it is closed, target 0.
            width: exists ? (label.implicitWidth + Math.round(14 * Colors.scale)) : 0
            height: label.implicitHeight

            // Hide entirely once the width hits 0 so the Row collapses the 7px spacing seamlessly
            visible: width > 0
            opacity: exists ? 1 : 0

            // Crucial: Keeps the button visually contained while the wrapper width shrinks/grows
            clip: true

            Behavior on width {
                NumberAnimation {
                    duration: Motion.normal
                    easing.type: Motion.easeOut
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: Motion.normal
                    easing.type: Motion.easeInOut
                }
            }

            // The actual visual indicator
            Rectangle {
                id: wsButton
                anchors.centerIn: parent
                width: label.implicitWidth + Math.round(14 * Colors.scale)
                height: label.implicitHeight
                radius: Math.round(6 * Colors.scale)

                color: isActive ? Colors.overlay : Colors.surface0
                border.width: Math.max(1, Math.round(1 * Colors.scale))
                border.color: isActive ? Qt.alpha(Colors.sky, 0.5) : Qt.alpha(Colors.overlay, 0.3)

                Behavior on color {
                    ColorAnimation {
                        duration: Motion.fast
                    }
                }

                Text {
                    id: label
                    anchors.centerIn: parent
                    text: wsWrapper.wsId
                    color: wsWrapper.isActive ? Colors.sky : Colors.text

                    font {
                        family: "Maple Mono NF"
                        pixelSize: Math.round(14 * Colors.scale)
                        weight: 500
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    // Standard Hyprland command to jump to the workspace
                    onClicked: Hyprland.dispatch("workspace " + wsWrapper.wsId)
                }
            }
        }
    }
}
