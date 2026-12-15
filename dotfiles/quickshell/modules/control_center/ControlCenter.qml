import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

PanelWindow {
    id: controlCenter

    visible: controlCenterVisible || card.opacity > 0

    implicitWidth: Math.round(900 * Colors.scale)
    implicitHeight: Math.round(600 * Colors.scale)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-control-center"

    HyprlandFocusGrab {
        active: controlCenterVisible
        onCleared: controlCenterVisible = false
    }

    // --- State -----------------------------------------------------------
    property bool controlCenterVisible: false
    property int selectedDate: -1   // index into eventsForSelectedDay, -1 = none
    property string newEventType: "lecture"

    // --- Calendar state --------------------------------------------------
    property int displayYear: new Date().getFullYear()
    property int displayMonth: new Date().getMonth()

    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    property int todayYear: new Date().getFullYear()
    property int todayMonth: new Date().getMonth()
    property int todayDay: new Date().getDate()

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

    property var eventsForSelectedDay: []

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

    function selectDay(dayNum, inMonth) {
        if (!inMonth)
            return;
        var dateStr = displayYear + "-" + String(displayMonth + 1).padStart(2, "0") + "-" + String(dayNum).padStart(2, "0");
        eventsForSelectedDay = EventStore.getEventsForDate(dateStr);
        selectedDate = dayNum;
    }

    function toggleVisibility() {
        controlCenterVisible = !controlCenterVisible;
        if (controlCenterVisible) {
            eventsForSelectedDay = EventStore.getTodaysEvents();
            selectedDate = todayDay;
        }
    }

    Component.onCompleted: {
        eventsForSelectedDay = EventStore.getTodaysEvents();
        selectedDate = todayDay;
    }

    onControlCenterVisibleChanged: {
        if (controlCenterVisible) {
            eventsForSelectedDay = EventStore.getTodaysEvents();
            selectedDate = todayDay;
        }
    }

    // --- Card ------------------------------------------------------------
    Rectangle {
        id: card
        anchors.fill: parent
        color: Colors.surface0
        radius: Math.round(12 * Colors.scale)
        border.color: Colors.overlay
        border.width: 1
        opacity: controlCenterVisible ? 1 : 0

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

            // ===== CALENDAR (top 50%) =====
            ColumnLayout {
                id: calendarColumn
                Layout.fillWidth: true
                Layout.preferredHeight: Math.round(260 * Colors.scale)
                Layout.minimumHeight: Math.round(200 * Colors.scale)
                spacing: Math.round(8 * Colors.scale)

                // Header: Month/Year + navigation
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Math.round(6 * Colors.scale)

                    Rectangle {
                        implicitWidth: Math.round(26 * Colors.scale)
                        implicitHeight: Math.round(26 * Colors.scale)
                        radius: Math.round(7 * Colors.scale)
                        color: prevMonthArea.containsMouse ? Colors.overlay : Colors.surface1
                        Behavior on color { ColorAnimation { duration: Motion.fast } }

                        Text {
                            anchors.centerIn: parent
                            text: "‹"
                            color: Colors.text
                            font.pixelSize: Math.round(15 * Colors.scale)
                            font.family: "Maple Mono NF"
                        }
                        MouseArea {
                            id: prevMonthArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: prevMonth()
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: Math.round(26 * Colors.scale)

                        Text {
                            anchors.centerIn: parent
                            text: controlCenter.monthNames[controlCenter.displayMonth] + " " + controlCenter.displayYear
                            color: (controlCenter.displayYear === controlCenter.todayYear && controlCenter.displayMonth === controlCenter.todayMonth)
                                ? Colors.text
                                : Colors.sky
                            font.pixelSize: Math.round(13 * Colors.scale)
                            font.weight: Font.DemiBold
                            font.family: "Maple Mono NF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                displayYear = todayYear;
                                displayMonth = todayMonth;
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: Math.round(26 * Colors.scale)
                        implicitHeight: Math.round(26 * Colors.scale)
                        radius: Math.round(7 * Colors.scale)
                        color: nextMonthArea.containsMouse ? Colors.overlay : Colors.surface1
                        Behavior on color { ColorAnimation { duration: Motion.fast } }

                        Text {
                            anchors.centerIn: parent
                            text: "›"
                            color: Colors.text
                            font.pixelSize: Math.round(15 * Colors.scale)
                            font.family: "Maple Mono NF"
                        }
                        MouseArea {
                            id: nextMonthArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: nextMonth()
                        }
                    }
                }

                // Weekday headers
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

                // Days grid
                GridLayout {
                    Layout.fillWidth: true
                    columns: 7
                    rowSpacing: Math.round(3 * Colors.scale)
                    columnSpacing: Math.round(2 * Colors.scale)

                    Repeater {
                        model: controlCenter.calendarCells

                        delegate: Rectangle {
                            id: dayCell
                            required property var modelData

                            Layout.fillWidth: true
                            implicitHeight: Math.round(28 * Colors.scale)
                            radius: Math.round(7 * Colors.scale)

                            color: modelData.isToday
                                ? Colors.sky
                                : (dayCellArea.containsMouse && modelData.inMonth ? Colors.surface1 : "transparent")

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
                                id: dayCellArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: controlCenter.selectDay(dayCell.modelData.day, dayCell.modelData.inMonth)
                            }
                        }
                    }
                }

                // Events for selected day
                Column {
                    Layout.fillWidth: true
                    spacing: Math.round(4 * Colors.scale)
                    visible: eventsForSelectedDay.length > 0

                    Text {
                        Layout.fillWidth: true
                        text: "Today"
                        color: Colors.text
                        font.pixelSize: Math.round(13 * Colors.scale)
                        font.weight: Font.DemiBold
                        font.family: "Maple Mono NF"
                    }

                    Repeater {
                        model: eventsForSelectedDay

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Math.round(30 * Colors.scale)
                            radius: Math.round(6 * Colors.scale)
                            color: eventTypeColor(modelData.type)
                            border.color: Colors.overlay
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: Math.round(6 * Colors.scale)
                                spacing: Math.round(8 * Colors.scale)

                                Text {
                                    text: modelData.type
                                    color: modelData.type === "exam" ? Colors.base : Colors.text
                                    font.pixelSize: Math.round(10 * Colors.scale)
                                    font.weight: Font.Bold
                                    font.family: "Maple Mono NF"
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: modelData.time
                                    color: modelData.type === "exam" ? Colors.base : Colors.subtext0
                                    font.pixelSize: Math.round(10 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: modelData.title
                                    color: modelData.type === "exam" ? Colors.base : Colors.text
                                    font.pixelSize: Math.round(11 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Text {
                                    text: "\u2716"
                                    color: modelData.type === "exam" ? Colors.base : Colors.subtext1
                                    font.pixelSize: Math.round(11 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    Layout.alignment: Qt.AlignVCenter

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: EventStore.removeEvent(modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }

                // Add event button
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.round(30 * Colors.scale)
                    radius: Math.round(6 * Colors.scale)
                    color: Colors.surface1
                    border.color: Colors.overlay
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Math.round(6 * Colors.scale)
                        spacing: Math.round(8 * Colors.scale)

                        Text {
                            text: "\u002b Add event"
                            color: Colors.text
                            font.pixelSize: Math.round(11 * Colors.scale)
                            font.family: "Maple Mono NF"
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: "\u2713"
                            color: Colors.text
                            font.pixelSize: Math.round(11 * Colors.scale)
                            font.family: "Maple Mono NF"
                            Layout.alignment: Qt.AlignVCenter

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: eventFormVisible = true
                            }
                        }
                    }
                }
            }

            // ===== BOTTOM ROW: POMODORO (25%) + SPOTIFY (75%) =====
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Math.round(12 * Colors.scale)

                // Pomodoro (25%)
                ColumnLayout {
                    id: pomodoroColumn
                    Layout.fillWidth: true
                    Layout.preferredWidth: Math.round(200 * Colors.scale)
                    Layout.minimumWidth: Math.round(160 * Colors.scale)
                    spacing: Math.round(8 * Colors.scale)

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.round(160 * Colors.scale)
                        radius: Math.round(12 * Colors.scale)
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Math.round(16 * Colors.scale)
                            spacing: Math.round(12 * Colors.scale)

                            Text {
                                text: "Pomodoro"
                                color: Colors.text
                                font.pixelSize: Math.round(14 * Colors.scale)
                                font.weight: Font.DemiBold
                                font.family: "Maple Mono NF"
                                Layout.alignment: Qt.AlignHCenter
                            }

                            Text {
                                id: pomodoroTime
                                text: "25:00"
                                color: Colors.text
                                font.pixelSize: Math.round(32 * Colors.scale)
                                font.weight: Font.Bold
                                font.family: "Maple Mono NF"
                                Layout.alignment: Qt.AlignHCenter
                            }

                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                spacing: Math.round(6 * Colors.scale)

                                Repeater {
                                    model: [25, 5, 10, 15]

                                    Rectangle {
                                        implicitWidth: Math.round(34 * Colors.scale)
                                        implicitHeight: Math.round(24 * Colors.scale)
                                        radius: Math.round(6 * Colors.scale)
                                        color: presetArea.containsMouse ? Colors.overlay : Colors.surface0
                                        border.color: Colors.overlay
                                        border.width: 1

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData + "m"
                                            color: Colors.text
                                            font.pixelSize: Math.round(10 * Colors.scale)
                                            font.family: "Maple Mono NF"
                                        }
                                        MouseArea {
                                            id: presetArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: pomodoroTime.text = (modelData < 10 ? "0" : "") + modelData + ":00"
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                spacing: Math.round(8 * Colors.scale)

                                Rectangle {
                                    implicitWidth: Math.round(30 * Colors.scale)
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: playArea.containsMouse ? Colors.sky : Colors.surface0
                                    border.color: Colors.overlay
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u25B6"
                                        color: Colors.base
                                        font.pixelSize: Math.round(14 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    MouseArea {
                                        id: playArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                    }
                                }

                                Rectangle {
                                    implicitWidth: Math.round(30 * Colors.scale)
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: stopArea.containsMouse ? Colors.red : Colors.surface0
                                    border.color: Colors.overlay
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u25A0"
                                        color: Colors.base
                                        font.pixelSize: Math.round(14 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    MouseArea {
                                        id: stopArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                    }
                                }
                            }
                        }
                    }
                }

                // Spotify (75%)
                ColumnLayout {
                    id: spotifyColumn
                    Layout.fillWidth: true
                    spacing: Math.round(8 * Colors.scale)

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.round(160 * Colors.scale)
                        radius: Math.round(12 * Colors.scale)
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Math.round(16 * Colors.scale)
                            spacing: Math.round(12 * Colors.scale)

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(8 * Colors.scale)

                                Rectangle {
                                    implicitWidth: Math.round(64 * Colors.scale)
                                    implicitHeight: Math.round(64 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: Colors.surface0
                                    border.color: Colors.overlay
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u266A"
                                        color: Colors.text
                                        font.pixelSize: Math.round(24 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Math.round(2 * Colors.scale)

                                    Text {
                                        id: spotifyTrack
                                        text: "No track playing"
                                        color: Colors.text
                                        font.pixelSize: Math.round(14 * Colors.scale)
                                        font.weight: Font.DemiBold
                                        font.family: "Maple Mono NF"
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        id: spotifyArtist
                                        text: "Artist name"
                                        color: Colors.subtext0
                                        font.pixelSize: Math.round(11 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: Math.round(4 * Colors.scale)
                                radius: Math.round(2 * Colors.scale)
                                color: Colors.overlay

                                Rectangle {
                                    id: spotifyProgress
                                    Layout.fillWidth: true
                                    implicitHeight: Math.round(4 * Colors.scale)
                                    radius: Math.round(2 * Colors.scale)
                                    color: Colors.sky
                                    width: Math.round(100 * Colors.scale) // placeholder progress
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(8 * Colors.scale)

                                Text {
                                    text: "3:45"
                                    color: Colors.subtext0
                                    font.pixelSize: Math.round(10 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: "4:20"
                                    color: Colors.subtext0
                                    font.pixelSize: Math.round(10 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    Layout.alignment: Qt.AlignVCenter
                                }
                            }

                            RowLayout {
                                Layout.alignment: Qt.AlignHCenter
                                spacing: Math.round(16 * Colors.scale)

                                Rectangle {
                                    implicitWidth: Math.round(30 * Colors.scale)
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: Colors.surface0
                                    border.color: Colors.overlay
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u23EE"
                                        color: Colors.text
                                        font.pixelSize: Math.round(14 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                }

                                Rectangle {
                                    implicitWidth: Math.round(30 * Colors.scale)
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: Colors.sky
                                    border.color: Colors.overlay
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u25B6"
                                        color: Colors.base
                                        font.pixelSize: Math.round(14 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                }

                                Rectangle {
                                    implicitWidth: Math.round(30 * Colors.scale)
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: Colors.surface0
                                    border.color: Colors.overlay
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "\u23ED"
                                        color: Colors.text
                                        font.pixelSize: Math.round(14 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ===== EVENT FORM MODAL =====
    Rectangle {
        id: eventForm
        anchors.fill: parent
        color: Qt.alpha(Colors.crust, 0.6)
        visible: eventFormVisible
        opacity: eventFormVisible ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Motion.normal
                easing.type: Motion.easeOut
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: eventFormVisible = false
        }

        Rectangle {
            id: eventFormCard
            anchors.centerIn: parent
            implicitWidth: Math.round(320 * Colors.scale)
            implicitHeight: Math.round(360 * Colors.scale)
            radius: Math.round(12 * Colors.scale)
            color: Colors.surface0
            border.color: Colors.overlay
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Math.round(16 * Colors.scale)
                spacing: Math.round(12 * Colors.scale)

                Text {
                    text: "Add Event"
                    color: Colors.text
                    font.pixelSize: Math.round(16 * Colors.scale)
                    font.weight: Font.DemiBold
                    font.family: "Maple Mono NF"
                }

                Text {
                    text: "Title"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }

                TextInput {
                    id: eventTitleInput
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * Colors.scale)
                    color: Colors.text
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.family: "Maple Mono NF"
                    background: Rectangle {
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1
                        radius: Math.round(6 * Colors.scale)
                    }
                    padding: Math.round(6 * Colors.scale)
                }

                Text {
                    text: "Type"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Math.round(6 * Colors.scale)

                    Repeater {
                        model: ["lecture", "exam", "meeting"]

                        Rectangle {
                            implicitWidth: Math.round(80 * Colors.scale)
                            implicitHeight: Math.round(26 * Colors.scale)
                            radius: Math.round(6 * Colors.scale)
                            color: newEventType === modelData ? Colors.primary : Colors.surface1
                            border.color: Colors.overlay
                            border.width: 1

                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                color: newEventType === modelData ? Colors.base : Colors.text
                                font.pixelSize: Math.round(10 * Colors.scale)
                                font.family: "Maple Mono NF"
                                font.weight: 500
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: newEventType = modelData
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                Text {
                    text: "Date"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }

                TextInput {
                    id: eventDateInput
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * Colors.scale)
                    color: Colors.text
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.family: "Maple Mono NF"
                    text: new Date().getFullYear() + "-" + String(new Date().getMonth() + 1).padStart(2, "0") + "-" + String(new Date().getDate()).padStart(2, "0")
                    background: Rectangle {
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1
                        radius: Math.round(6 * Colors.scale)
                    }
                    padding: Math.round(6 * Colors.scale)
                }

                Text {
                    text: "Time (HH:MM)"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }

                TextInput {
                    id: eventTimeInput
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * Colors.scale)
                    color: Colors.text
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.family: "Maple Mono NF"
                    text: "09:00"
                    background: Rectangle {
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1
                        radius: Math.round(6 * Colors.scale)
                    }
                    padding: Math.round(6 * Colors.scale)
                }

                Text {
                    text: "Duration (min)"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }

                TextInput {
                    id: eventDurationInput
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * Colors.scale)
                    color: Colors.text
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.family: "Maple Mono NF"
                    text: "50"
                    background: Rectangle {
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1
                        radius: Math.round(6 * Colors.scale)
                    }
                    padding: Math.round(6 * Colors.scale)
                }

                Text {
                    text: "Notify before (min)"
                    color: Colors.subtext0
                    font.pixelSize: Math.round(11 * Colors.scale)
                    font.family: "Maple Mono NF"
                }

                TextInput {
                    id: eventNotifyInput
                    Layout.fillWidth: true
                    implicitHeight: Math.round(28 * Colors.scale)
                    color: Colors.text
                    font.pixelSize: Math.round(13 * Colors.scale)
                    font.family: "Maple Mono NF"
                    text: "10"
                    background: Rectangle {
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1
                        radius: Math.round(6 * Colors.scale)
                    }
                    padding: Math.round(6 * Colors.scale)
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Math.round(8 * Colors.scale)

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Math.round(30 * Colors.scale)
                        radius: Math.round(6 * Colors.scale)
                        color: Colors.surface1
                        border.color: Colors.overlay
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            color: Colors.text
                            font.pixelSize: Math.round(11 * Colors.scale)
                            font.family: "Maple Mono NF"
                            Layout.alignment: Qt.AlignHCenter
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: eventFormVisible = false
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Math.round(30 * Colors.scale)
                        radius: Math.round(6 * Colors.scale)
                        color: Colors.primary
                        border.color: Colors.overlay
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "Save"
                            color: Colors.base
                            font.pixelSize: Math.round(11 * Colors.scale)
                            font.family: "Maple Mono NF"
                            Layout.alignment: Qt.AlignHCenter
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                EventStore.addEvent({
                                    id: Date.now().toString(),
                                    title: eventTitleInput.text,
                                    type: newEventType,
                                    date: eventDateInput.text,
                                    time: eventTimeInput.text,
                                    duration: parseInt(eventDurationInput.text) || 50,
                                    notifyBefore: parseInt(eventNotifyInput.text) || 10
                                });
                                eventFormVisible = false;
                                eventTitleInput.text = "";
                                eventsForSelectedDay = EventStore.getTodaysEvents();
                            }
                        }
                    }
                }
            }
        }
    }

    property bool eventFormVisible: false

    // Helper: color for event type
    function eventTypeColor(type) {
        if (type === "exam")
            return Colors.red;
        if (type === "meeting")
            return Colors.orange;
        if (type === "lecture")
            return Colors.green;
        return Colors.blue;
    }
}
