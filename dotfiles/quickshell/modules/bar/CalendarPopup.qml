// modules/bar/CalendarPopup.qml

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

PanelWindow {
    id: root

    property bool shown: false

    // 0 = hidden (slid up behind bar), 1 = fully visible
    property real slideProgress: shown ? 1 : 0
    Behavior on slideProgress {
        NumberAnimation {
            duration: root.shown ? Motion.enter : Motion.exit
            easing.type: root.shown ? Motion.easeOut : Motion.easeIn
        }
    }

    visible: shown || slideProgress > 0

    anchors {
        top: true
    }
    margins {
        top: Math.round(32 * Colors.scale)
    }

    readonly property int shadowPad: Math.round(14 * Colors.scale)
    readonly property int cardWidth: Math.round(272 * Colors.scale)
    readonly property int cardHeight: cardCol.implicitHeight + Math.round(24 * Colors.scale)

    implicitWidth: cardWidth + shadowPad * 2
    implicitHeight: cardHeight + shadowPad

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-calendar"

    HyprlandFocusGrab {
        active: root.shown
        onCleared: root.shown = false
    }

    // Current date & displayed month state
    property int todayYear: new Date().getFullYear()
    property int todayMonth: new Date().getMonth()
    property int todayDay: new Date().getDate()

    property int displayYear: todayYear
    property int displayMonth: todayMonth

    onShownChanged: {
        if (shown) {
            const now = new Date();
            todayYear = now.getFullYear();
            todayMonth = now.getMonth();
            todayDay = now.getDate();
            displayYear = todayYear;
            displayMonth = todayMonth;
        }
    }

    function prevMonth() {
        if (displayMonth === 0) {
            displayMonth = 11;
            displayYear -= 1;
        } else {
            displayMonth -= 1;
        }
    }

    function nextMonth() {
        if (displayMonth === 11) {
            displayMonth = 0;
            displayYear += 1;
        } else {
            displayMonth += 1;
        }
    }

    function goToday() {
        displayYear = todayYear;
        displayMonth = todayMonth;
    }

    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    readonly property var calendarCells: {
        const firstDay = new Date(displayYear, displayMonth, 1);
        const startOffset = (firstDay.getDay() + 6) % 7; // Monday-first
        const daysInMonth = new Date(displayYear, displayMonth + 1, 0).getDate();
        const daysInPrev = new Date(displayYear, displayMonth, 0).getDate();

        const cells = [];
        for (let i = 0; i < 42; i++) {
            let dayNum;
            let inMonth = false;
            let isToday = false;

            if (i < startOffset) {
                dayNum = daysInPrev - startOffset + i + 1;
            } else if (i < startOffset + daysInMonth) {
                dayNum = i - startOffset + 1;
                inMonth = true;
                isToday = (displayYear === todayYear && displayMonth === todayMonth && dayNum === todayDay);
            } else {
                dayNum = i - (startOffset + daysInMonth) + 1;
            }

            cells.push({ day: dayNum, inMonth: inMonth, isToday: isToday });
        }
        return cells;
    }

    // Clip container so the card slides cleanly out from under the bar
    Item {
        anchors.fill: parent
        clip: true

        Item {
            id: slideWrapper
            x: root.shadowPad
            y: -root.cardHeight * (1 - root.slideProgress) + Math.round(6 * Colors.scale) * root.slideProgress
            width: root.cardWidth
            height: root.cardHeight
            opacity: root.slideProgress

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: 14
                shadowBlur: 0.8
                shadowColor: Qt.alpha(Colors.crust, 0.75)
            }

            Rectangle {
                id: card
                anchors.fill: parent
                color: Colors.surface0
                radius: Math.round(14 * Colors.scale)
                border.color: Colors.overlay
                border.width: Math.max(1, Math.round(1 * Colors.scale))

                ColumnLayout {
                    id: cardCol
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: Math.round(12 * Colors.scale)
                    }
                    spacing: Math.round(10 * Colors.scale)

                    // ── Header: Month/Year + Navigation ───────────────────
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Math.round(6 * Colors.scale)

                        // Prev month
                        Rectangle {
                            implicitWidth: Math.round(26 * Colors.scale)
                            implicitHeight: Math.round(26 * Colors.scale)
                            radius: Math.round(7 * Colors.scale)
                            color: prevArea.containsMouse ? Colors.overlay : Colors.surface1
                            Behavior on color { ColorAnimation { duration: Motion.fast } }

                            Text {
                                anchors.centerIn: parent
                                text: "‹"
                                color: Colors.text
                                font.pixelSize: Math.round(15 * Colors.scale)
                                font.family: "Maple Mono NF"
                            }
                            MouseArea {
                                id: prevArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.prevMonth()
                            }
                        }

                        // Month & Year (click to jump back to today)
                        Item {
                            Layout.fillWidth: true
                            implicitHeight: Math.round(26 * Colors.scale)

                            Text {
                                anchors.centerIn: parent
                                text: root.monthNames[root.displayMonth] + " " + root.displayYear
                                color: (root.displayYear === root.todayYear && root.displayMonth === root.todayMonth)
                                    ? Colors.text
                                    : Colors.sky
                                font.pixelSize: Math.round(13 * Colors.scale)
                                font.weight: Font.DemiBold
                                font.family: "Maple Mono NF"
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.goToday()
                            }
                        }

                        // Next month
                        Rectangle {
                            implicitWidth: Math.round(26 * Colors.scale)
                            implicitHeight: Math.round(26 * Colors.scale)
                            radius: Math.round(7 * Colors.scale)
                            color: nextArea.containsMouse ? Colors.overlay : Colors.surface1
                            Behavior on color { ColorAnimation { duration: Motion.fast } }

                            Text {
                                anchors.centerIn: parent
                                text: "›"
                                color: Colors.text
                                font.pixelSize: Math.round(15 * Colors.scale)
                                font.family: "Maple Mono NF"
                            }
                            MouseArea {
                                id: nextArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.nextMonth()
                            }
                        }
                    }

                    // ── Weekday headers ───────────────────────────────────
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 7
                        columnSpacing: Math.round(2 * Colors.scale)

                        Repeater {
                            model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

                            Text {
                                required property string modelData
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                color: Colors.subtext0
                                font.pixelSize: Math.round(11 * Colors.scale)
                                font.weight: Font.DemiBold
                                font.family: "Maple Mono NF"
                            }
                        }
                    }

                    // ── Days grid (6 weeks × 7 days) ──────────────────────
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 7
                        rowSpacing: Math.round(3 * Colors.scale)
                        columnSpacing: Math.round(2 * Colors.scale)

                        Repeater {
                            model: root.calendarCells

                            delegate: Rectangle {
                                id: dayCell
                                required property var modelData

                                Layout.fillWidth: true
                                implicitHeight: Math.round(28 * Colors.scale)
                                radius: Math.round(7 * Colors.scale)

                                color: modelData.isToday
                                    ? Colors.sky
                                    : (dayArea.containsMouse && modelData.inMonth ? Colors.surface1 : "transparent")

                                Behavior on color { ColorAnimation { duration: Motion.fast } }

                                Text {
                                    anchors.centerIn: parent
                                    text: dayCell.modelData.day
                                    color: dayCell.modelData.isToday
                                        ? Colors.base
                                        : (dayCell.modelData.inMonth ? Colors.text : Qt.alpha(Colors.subtext0, 0.45))
                                    font.pixelSize: Math.round(12 * Colors.scale)
                                    font.weight: dayCell.modelData.isToday ? Font.Bold : Font.Normal
                                    font.family: "Maple Mono NF"
                                }

                                MouseArea {
                                    id: dayArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
