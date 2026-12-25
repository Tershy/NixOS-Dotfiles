// modules/bar/SystemTray.qml

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import qs.config

RowLayout {
    id: root
    spacing: Math.round(4 * Colors.scale)

    property bool pinned: false
    readonly property bool expanded: root.pinned || hoverHandler.hovered

    // HoverHandler observes pointer hover across both the toggle button
    // and the revealed tray icons without blocking child clicks.
    HoverHandler {
        id: hoverHandler
    }

    // Clipping container that expands to the left of the toggle button
    Item {
        id: trayClip
        clip: true
        enabled: root.expanded
        Layout.preferredWidth: root.expanded ? iconsRow.implicitWidth : 0
        Layout.preferredHeight: Math.round(20 * Colors.scale)
        opacity: root.expanded ? 1 : 0

        Behavior on Layout.preferredWidth {
            NumberAnimation {
                duration: Motion.normal
                easing.type: Motion.easeInOut
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Motion.fast
                easing.type: Motion.easeOut
            }
        }

        RowLayout {
            id: iconsRow
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Math.round(4 * Colors.scale)

            // Placeholder to keep a small slide-out area when no tray items exist
            Item {
                visible: SystemTray.items.values.length === 0
                Layout.preferredWidth: Math.round(24 * Colors.scale)
                Layout.preferredHeight: Math.round(20 * Colors.scale)
            }

            Repeater {
                model: SystemTray.items

                delegate: Item {
                    id: slot
                    required property var modelData

                    Layout.preferredWidth: Math.round(24 * Colors.scale)
                    Layout.preferredHeight: Math.round(18 * Colors.scale)

                    // Opens the item's native menu just below the icon.
                    // display() needs the window (not an Item) and window-relative coords.
                    function openMenu() {
                        if (!modelData.hasMenu)
                            return;
                        const p = slot.mapToItem(null, 0, slot.height);
                        modelData.display(QsWindow.window, p.x, p.y);
                    }

                    Rectangle {
                        id: bg
                        anchors.fill: parent
                        radius: Math.max(1, Math.round(2 * Colors.scale))
                        color: "transparent"

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

                            onEntered: bg.color = Colors.overlay
                            onExited: bg.color = "transparent"

                            onClicked: mouse => {
                                if (mouse.button === Qt.LeftButton) {
                                    // menu-only items (activate() does nothing) open their menu instead
                                    if (slot.modelData.onlyMenu)
                                        slot.openMenu();
                                    else
                                        slot.modelData.activate();
                                } else if (mouse.button === Qt.RightButton) {
                                    slot.openMenu();
                                } else if (mouse.button === Qt.MiddleButton) {
                                    slot.modelData.secondaryActivate();
                                }
                            }
                        }

                        Image {
                            source: slot.modelData.icon
                            width: Math.round(16 * Colors.scale)
                            height: Math.round(16 * Colors.scale)
                            anchors.centerIn: parent
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }
                }
            }
        }
    }

    // Toggle button: hover temporarily slides the tray out; click pins/unpins it
    Item {
        id: toggleButton
        implicitWidth: Math.round(20 * Colors.scale)
        implicitHeight: Math.round(20 * Colors.scale)

        Rectangle {
            anchors.fill: parent
            radius: Math.max(1, Math.round(4 * Colors.scale))
            color: root.pinned ? Colors.overlay : (toggleArea.containsMouse ? Colors.surface0 : "transparent")

            Behavior on color {
                ColorAnimation {
                    duration: Motion.fast
                    easing.type: Motion.easeOut
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(0xF0141) // nf-md-chevron_left
            color: SystemTray.items.values.length > 0 ? Colors.text : Colors.surface1
            rotation: root.expanded ? 180 : 0

            font {
                family: "Maple Mono NF"
                pixelSize: Math.round(14 * Colors.scale)
            }

            Behavior on rotation {
                NumberAnimation {
                    duration: Motion.normal
                    easing.type: Motion.easeInOut
                }
            }
        }

        MouseArea {
            id: toggleArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.pinned = !root.pinned
        }
    }
}
