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
                Layout.fillWidth: true
                spacing: Math.round(4 * Colors.scale)

                Text {
                    text: "Select Wallpaper"
                    color: Colors.text
                    font.pixelSize: Math.round(16 * Colors.scale)
                    font.bold: true
                }

                Text {
                    visible: WallpaperState.currentWallpaper !== ""
                    text: "Current: " + WallpaperState.currentWallpaper.split("/").pop()
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                    elide: Text.ElideRight
                }
            }

            // ── Scheme selector ─────────────────────────────────
            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Scheme:"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(12 * Colors.scale)
                    font.family: "Maple Mono NF"
                    Layout.alignment: Qt.AlignLeft
                }

                Repeater {
                    model: ["scheme-vibrant", "scheme-tonal-spot"]

                    Rectangle {
                        required property string modelData

                        implicitWidth: Math.round(100 * Colors.scale)
                        implicitHeight: Math.round(26 * Colors.scale)
                        radius: Math.round(6 * Colors.scale)
                        color: WallpaperState.schemeType === modelData ? Colors.sky : Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: modelData.replace("scheme-", "")
                            color: WallpaperState.schemeType === modelData ? Colors.base : Colors.text
                            font.pixelSize: Math.round(10 * Colors.scale)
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

                Item { Layout.fillWidth: true }
            }

            // ── Preview of selected wallpaper ───────────────────
            Rectangle {
                id: preview
                Layout.fillWidth: true
                Layout.preferredHeight: Math.round(150 * Colors.scale)
                radius: Math.round(8 * Colors.scale)
                color: Colors.surface1
                border.color: Colors.overlay
                border.width: 1
                clip: true

                Image {
                    id: previewImage
                    anchors.fill: parent
                    source: WallpaperState.currentWallpaper !== ""
                        ? "file://" + WallpaperState.currentWallpaper
                        : ""
                    sourceSize: Qt.size(Math.round(700 * Colors.scale), Math.round(150 * Colors.scale))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Text {
                    visible: WallpaperState.currentWallpaper === ""
                    anchors.centerIn: parent
                    text: "No wallpaper selected"
                    color: Colors.subtext1
                    font.pixelSize: Math.round(12 * Colors.scale)
                    font.family: "Maple Mono NF"
                }
            }

            // ── Wallpaper grid ──────────────────────────────────
            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                // Calculate columns so no empty space on right
                property int columns: Math.max(1, Math.floor(width / Math.round(150 * Colors.scale)))
                cellWidth: width / columns
                cellHeight: Math.round(110 * Colors.scale)

                model: WallpaperState.wallpapers

                delegate: Item {
                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        id: tile
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.round(140 * Colors.scale)
                        height: Math.round(100 * Colors.scale)
                        radius: Math.round(8 * Colors.scale)
                        color: Colors.surface1
                        border.color: WallpaperState.currentWallpaper === modelData ? Colors.sky : "transparent"
                        border.width: WallpaperState.currentWallpaper === modelData ? 2 : 1

                        Image {
                            anchors.fill: parent
                            anchors.margins: Math.round(2 * Colors.scale)
                            source: "file://" + modelData
                            sourceSize: Qt.size(Math.round(280 * Colors.scale), Math.round(200 * Colors.scale))
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                WallpaperState.setWallpaper(modelData);
                                WallpaperState.hidePicker();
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
