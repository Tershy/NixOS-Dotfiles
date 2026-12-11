import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config

PanelWindow {
    id: pickerWindow

    visible: WallpaperState.pickerVisible || card.opacity > 0

    implicitWidth: Math.round(720 * Colors.scale)
    implicitHeight: Math.round(560 * Colors.scale)
    color: "transparent"

    HyprlandFocusGrab {
        active: WallpaperState.pickerVisible
        onCleared: WallpaperState.hidePicker()
    }

    Rectangle {
        id: card
        anchors.fill: parent
        color: Colors.surface0
        radius: Math.round(12 * Colors.scale)
        border.color: Colors.overlay
        border.width: 1
        opacity: WallpaperState.pickerVisible ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Motion.normal
                easing.type: Motion.easeOut
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Math.round(16 * Colors.scale)
            spacing: Math.round(12 * Colors.scale)

            // ── Header ──────────────────────────────────────────
            Column {
                spacing: Math.round(4 * Colors.scale)

                Text {
                    text: "Select Wallpaper"
                    color: Colors.text
                    font.pixelSize: Math.round(16 * Colors.scale)
                    font.bold: true
                }

                Text {
                    visible: WallpaperState.currentWallpaper !== ""
                    text: WallpaperState.currentWallpaper.split("/").pop()
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                    elide: Text.ElideLeft
                    width: parent.width
                }
            }

            // ── Scheme selector ─────────────────────────────────
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Math.round(4 * Colors.scale)

                Repeater {
                    model: ["scheme-vibrant", "scheme-tonal-spot"]

                    Rectangle {
                        required property string modelData

                        implicitWidth: Math.round(100 * Colors.scale)
                        implicitHeight: Math.round(28 * Colors.scale)
                        radius: Math.round(6 * Colors.scale)
                        color: WallpaperState.schemeType === modelData
                            ? Colors.primary
                            : Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: modelData.replace("scheme-", "")
                            color: WallpaperState.schemeType === modelData
                                ? Colors.base
                                : Colors.text
                            font.pixelSize: Math.round(11 * Colors.scale)
                            font.family: "Maple Mono NF"
                            font.weight: 500
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: WallpaperState.setSchemeType(modelData)
                        }
                    }
                }
            }

            // ── Wallpaper grid ──────────────────────────────────
            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                cellWidth: Math.round(140 * Colors.scale)
                cellHeight: Math.round(100 * Colors.scale)

                model: WallpaperState.wallpapers

                delegate: Item {
                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: Math.round(6 * Colors.scale)
                        radius: Math.round(8 * Colors.scale)
                        color: Colors.surface1
                        border.color: WallpaperState.currentWallpaper === modelData ? Colors.sky : "transparent"
                        border.width: WallpaperState.currentWallpaper === modelData ? 2 : 1

                        Behavior on border.color {
                            ColorAnimation { duration: Motion.fast }
                        }

                        Image {
                            anchors.fill: parent
                            anchors.margins: Math.round(2 * Colors.scale)
                            source: "file://" + modelData
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: Math.round(200 * Colors.scale)
                            sourceSize.height: Math.round(120 * Colors.scale)
                        }

                        // Selected indicator overlay
                        Rectangle {
                            visible: WallpaperState.currentWallpaper === modelData
                            anchors.fill: parent
                            anchors.margins: Math.round(6 * Colors.scale)
                            radius: Math.round(8 * Colors.scale)
                            border.color: Colors.sky
                            border.width: 2
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: {
                                if (!pressed)
                                    scaleAnim.start()
                            }
                            onExited: {
                                if (!pressed)
                                    scaleAnimBack.start()
                            }
                            onPressed: (mouse) => {
                                pressed = true
                            }
                            onReleased: (mouse) => {
                                pressed = false
                                WallpaperState.setWallpaper(modelData);
                                WallpaperState.hidePicker();
                            }
                            property bool pressed: false
                        }

                        SequentialAnimation {
                            id: scaleAnim
                            NumberAnimation {
                                target: grid
                                property: "cellWidth"
                                to: Math.round(150 * Colors.scale)
                                duration: Motion.fast
                                easing.type: Motion.easeOut
                            }
                            NumberAnimation {
                                target: grid
                                property: "cellHeight"
                                to: Math.round(106 * Colors.scale)
                                duration: Motion.fast
                                easing.type: Motion.easeOut
                            }
                        }
                        SequentialAnimation {
                            id: scaleAnimBack
                            NumberAnimation {
                                target: grid
                                property: "cellWidth"
                                to: Math.round(140 * Colors.scale)
                                duration: Motion.fast
                                easing.type: Motion.easeOut
                            }
                            NumberAnimation {
                                target: grid
                                property: "cellHeight"
                                to: Math.round(100 * Colors.scale)
                                duration: Motion.fast
                                easing.type: Motion.easeOut
                            }
                        }
                    }
                }
            }

            // ── Empty state ─────────────────────────────────────
            Column {
                visible: WallpaperState.wallpapers.length === 0 && WallpaperState.scanError === ""
                Layout.alignment: Qt.AlignCenter
                spacing: Math.round(8 * Colors.scale)

                Text {
                    text: "No wallpapers found"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.family: "Maple Mono NF"
                    horizontalAlignment: Text.AlignHCenter
                }

                Text {
                    text: "Drop images into ~/Pictures/Wallpapers"
                    color: Colors.subtext1
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            // ── Scan error state ────────────────────────────────
            Text {
                visible: WallpaperState.scanError !== ""
                Layout.alignment: Qt.AlignCenter
                text: "Scan error:\n" + WallpaperState.scanError
                color: Colors.red
                font.pixelSize: Math.round(13 * Colors.scale)
                font.family: "Maple Mono NF"
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
