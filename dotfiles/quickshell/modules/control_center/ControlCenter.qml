// modules/control_center/ControlCenter.qml

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.modules.control_center

PanelWindow {
    id: root

    property bool controlCenterVisible: false
    property bool eventFormVisible: false
    property string newEventType: "lecture"

    property int todayYear: new Date().getFullYear()
    property int todayMonth: new Date().getMonth()
    property int todayDay: new Date().getDate()

    property int displayYear: todayYear
    property int displayMonth: todayMonth
    property string selectedDateStr: EventStore.todayString()

    // 0 = hidden behind bar, 1 = slid down
    property real slideProgress: controlCenterVisible ? 1 : 0
    Behavior on slideProgress {
        NumberAnimation {
            duration: root.controlCenterVisible ? Motion.enter : Motion.exit
            easing.type: root.controlCenterVisible ? Motion.easeOut : Motion.easeIn
        }
    }

    visible: controlCenterVisible || slideProgress > 0

    anchors {
        top: true
    }
    margins {
        top: Math.round(32 * Colors.scale)
    }

    readonly property int shadowPad: Math.round(14 * Colors.scale)
    readonly property int cardWidth: Math.round(620 * Colors.scale)
    readonly property int cardHeight: Math.round(340 * Colors.scale)

    implicitWidth: cardWidth + shadowPad * 2
    implicitHeight: cardHeight + shadowPad

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-control-center"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    HyprlandFocusGrab {
        active: root.controlCenterVisible
        onCleared: root.hide()
    }

    function show() {
        const now = new Date();
        todayYear = now.getFullYear();
        todayMonth = now.getMonth();
        todayDay = now.getDate();
        displayYear = todayYear;
        displayMonth = todayMonth;
        selectedDateStr = EventStore.todayString();
        eventFormVisible = false;
        controlCenterVisible = true;
    }

    function hide() {
        eventFormVisible = false;
        controlCenterVisible = false;
    }

    function toggleVisibility() {
        if (controlCenterVisible)
            hide();
        else
            show();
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
        selectedDateStr = EventStore.todayString();
    }

    function openAddForm() {
        eventTitleInput.text = "";
        eventDateInput.text = selectedDateStr;
        eventTimeInput.text = "09:00";
        eventDurationInput.text = "50";
        eventNotifyInput.text = "10";
        newEventType = "lecture";
        eventFormVisible = true;
        Qt.callLater(() => eventTitleInput.forceActiveFocus());
    }

    function saveEventForm() {
        const title = eventTitleInput.text.trim();
        if (title === "") {
            eventTitleInput.forceActiveFocus();
            return;
        }
        const dateVal = eventDateInput.text.trim();
        const targetDate = /^\d{4}-\d{2}-\d{2}$/.test(dateVal) ? dateVal : selectedDateStr;

        EventStore.addEvent({
            id: Date.now().toString(),
            title: title,
            type: newEventType,
            date: targetDate,
            time: eventTimeInput.text.trim() || "09:00",
            duration: parseInt(eventDurationInput.text) || 50,
            notifyBefore: parseInt(eventNotifyInput.text) || 0
        });
        selectedDateStr = targetDate;
        eventFormVisible = false;
    }

    function eventTypeColor(type) {
        if (type === "exam")
            return Colors.red;
        if (type === "meeting")
            return Colors.orange;
        if (type === "lecture")
            return Colors.green;
        return Colors.blue;
    }

    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    readonly property var selectedDayEvents: {
        // Touch EventStore.events so QML re-evaluates when events change
        var _all = EventStore.events;
        return EventStore.getEventsForDate(selectedDateStr);
    }

    readonly property var upcomingEvents: {
        var _all = EventStore.events;
        return EventStore.getUpcomingEvents(4);
    }

    readonly property var calendarCells: {
        var _all = EventStore.events;
        const firstDay = new Date(displayYear, displayMonth, 1);
        const startOffset = (firstDay.getDay() + 6) % 7;
        const daysInMonth = new Date(displayYear, displayMonth + 1, 0).getDate();
        const daysInPrev = new Date(displayYear, displayMonth, 0).getDate();
        const todayStr = EventStore.formatDate(todayYear, todayMonth, todayDay);

        const cells = [];
        for (let i = 0; i < 42; i++) {
            let dayNum;
            let inMonth = false;
            let dateStr = "";
            let isToday = false;
            let isSelected = false;
            let hasEvents = false;

            if (i < startOffset) {
                dayNum = daysInPrev - startOffset + i + 1;
            } else if (i < startOffset + daysInMonth) {
                dayNum = i - startOffset + 1;
                inMonth = true;
                dateStr = EventStore.formatDate(displayYear, displayMonth, dayNum);
                isToday = (dateStr === todayStr);
                isSelected = (dateStr === selectedDateStr);
                hasEvents = EventStore.getEventsForDate(dateStr).length > 0;
            } else {
                dayNum = i - (startOffset + daysInMonth) + 1;
            }

            cells.push({
                day: dayNum,
                inMonth: inMonth,
                dateStr: dateStr,
                isToday: isToday,
                isSelected: isSelected,
                hasEvents: hasEvents
            });
        }
        return cells;
    }

    Item {
        anchors.fill: parent
        clip: true

        Keys.onEscapePressed: {
            if (root.eventFormVisible)
                root.eventFormVisible = false;
            else
                root.hide();
        }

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

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: Math.round(14 * Colors.scale)
                    spacing: Math.round(14 * Colors.scale)

                    // ── LEFT: Calendar ──────────────────────────────────
                    ColumnLayout {
                        Layout.preferredWidth: Math.round(276 * Colors.scale)
                        Layout.fillHeight: true
                        spacing: Math.round(10 * Colors.scale)

                        // Month/Year navigation
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Math.round(6 * Colors.scale)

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
                            Layout.fillHeight: true
                            columns: 7
                            rowSpacing: Math.round(3 * Colors.scale)
                            columnSpacing: Math.round(2 * Colors.scale)

                            Repeater {
                                model: root.calendarCells

                                delegate: Rectangle {
                                    id: dayCell
                                    required property var modelData

                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: Math.round(7 * Colors.scale)

                                    color: modelData.isToday
                                        ? Colors.sky
                                        : (modelData.isSelected
                                            ? Colors.surface1
                                            : (dayArea.containsMouse && modelData.inMonth ? Qt.alpha(Colors.surface1, 0.6) : "transparent"))
                                    border.width: modelData.isSelected && !modelData.isToday ? 1 : 0
                                    border.color: Colors.sky

                                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: Math.round(2 * Colors.scale)

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: dayCell.modelData.day
                                            color: dayCell.modelData.isToday
                                                ? Colors.base
                                                : (dayCell.modelData.inMonth ? Colors.text : Qt.alpha(Colors.subtext0, 0.45))
                                            font.pixelSize: Math.round(12 * Colors.scale)
                                            font.weight: (dayCell.modelData.isToday || dayCell.modelData.isSelected) ? Font.Bold : Font.Normal
                                            font.family: "Maple Mono NF"
                                        }

                                        Rectangle {
                                            visible: dayCell.modelData.hasEvents
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: Math.round(4 * Colors.scale)
                                            height: Math.round(4 * Colors.scale)
                                            radius: width / 2
                                            color: dayCell.modelData.isToday ? Colors.base : Colors.sky
                                        }
                                    }

                                    MouseArea {
                                        id: dayArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: dayCell.modelData.inMonth ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        onClicked: {
                                            if (dayCell.modelData.inMonth) {
                                                root.selectedDateStr = dayCell.modelData.dateStr;
                                                root.eventFormVisible = false;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Divider
                    Rectangle {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        color: Colors.overlay
                        opacity: 0.5
                    }

                    // ── RIGHT: Events / Add Form ────────────────────────
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: Math.round(10 * Colors.scale)

                        // Header
                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                Layout.fillWidth: true
                                text: root.eventFormVisible
                                    ? "New Event"
                                    : (root.selectedDateStr === EventStore.todayString() ? "Today's Events" : root.selectedDateStr)
                                color: Colors.text
                                font.pixelSize: Math.round(13 * Colors.scale)
                                font.weight: Font.DemiBold
                                font.family: "Maple Mono NF"
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                visible: !root.eventFormVisible
                                implicitWidth: addLabel.implicitWidth + Math.round(14 * Colors.scale)
                                implicitHeight: Math.round(26 * Colors.scale)
                                radius: Math.round(7 * Colors.scale)
                                color: addBtnArea.containsMouse ? Colors.sky : Colors.surface1
                                Behavior on color { ColorAnimation { duration: Motion.fast } }

                                Text {
                                    id: addLabel
                                    anchors.centerIn: parent
                                    text: "+ Add"
                                    color: addBtnArea.containsMouse ? Colors.base : Colors.text
                                    font.pixelSize: Math.round(11 * Colors.scale)
                                    font.weight: Font.DemiBold
                                    font.family: "Maple Mono NF"
                                }

                                MouseArea {
                                    id: addBtnArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.openAddForm()
                                }
                            }
                        }

                        // ── Events List View ────────────────────────────
                        Item {
                            visible: !root.eventFormVisible
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            ListView {
                                id: eventsList
                                anchors.fill: parent
                                clip: true
                                spacing: Math.round(6 * Colors.scale)
                                model: root.selectedDayEvents.length > 0 ? root.selectedDayEvents : root.upcomingEvents

                                header: Text {
                                    visible: root.selectedDayEvents.length === 0 && root.upcomingEvents.length > 0
                                    text: "No events on this day — Upcoming:"
                                    color: Colors.subtext0
                                    font.pixelSize: Math.round(11 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    bottomPadding: Math.round(6 * Colors.scale)
                                }

                                delegate: Rectangle {
                                    id: evCard
                                    required property var modelData
                                    width: eventsList.width
                                    implicitHeight: evRow.implicitHeight + Math.round(14 * Colors.scale)
                                    radius: Math.round(8 * Colors.scale)
                                    color: Colors.surface1

                                    RowLayout {
                                        id: evRow
                                        anchors {
                                            left: parent.left
                                            right: parent.right
                                            verticalCenter: parent.verticalCenter
                                            margins: Math.round(8 * Colors.scale)
                                        }
                                        spacing: Math.round(8 * Colors.scale)

                                        Rectangle {
                                            Layout.preferredWidth: Math.round(4 * Colors.scale)
                                            Layout.preferredHeight: Math.round(28 * Colors.scale)
                                            radius: Math.round(2 * Colors.scale)
                                            color: root.eventTypeColor(evCard.modelData.type)
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: Math.round(2 * Colors.scale)

                                            Text {
                                                Layout.fillWidth: true
                                                text: evCard.modelData.title
                                                color: Colors.text
                                                font.pixelSize: Math.round(12 * Colors.scale)
                                                font.weight: Font.DemiBold
                                                font.family: "Maple Mono NF"
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: (root.selectedDayEvents.length === 0 ? evCard.modelData.date + " · " : "")
                                                    + (evCard.modelData.time || "")
                                                    + " · " + (evCard.modelData.duration || 50) + "m"
                                                    + " · " + (evCard.modelData.type || "event")
                                                color: Colors.subtext0
                                                font.pixelSize: Math.round(10 * Colors.scale)
                                                font.family: "Maple Mono NF"
                                                elide: Text.ElideRight
                                            }
                                        }

                                        Rectangle {
                                            implicitWidth: Math.round(22 * Colors.scale)
                                            implicitHeight: Math.round(22 * Colors.scale)
                                            radius: Math.round(6 * Colors.scale)
                                            color: delArea.containsMouse ? Colors.red : "transparent"
                                            Behavior on color { ColorAnimation { duration: Motion.fast } }

                                            Text {
                                                anchors.centerIn: parent
                                                text: "×"
                                                color: delArea.containsMouse ? Colors.base : Colors.subtext0
                                                font.pixelSize: Math.round(13 * Colors.scale)
                                                font.family: "Maple Mono NF"
                                            }

                                            MouseArea {
                                                id: delArea
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: EventStore.removeEvent(evCard.modelData.id)
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: root.selectedDayEvents.length === 0 && root.upcomingEvents.length === 0
                                text: "No events scheduled.\nClick + Add to create one."
                                horizontalAlignment: Text.AlignHCenter
                                color: Colors.subtext0
                                font.pixelSize: Math.round(12 * Colors.scale)
                                font.family: "Maple Mono NF"
                            }
                        }

                        // ── Add Event Form ──────────────────────────────
                        ColumnLayout {
                            visible: root.eventFormVisible
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: Math.round(8 * Colors.scale)

                            // Title input
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: Math.round(32 * Colors.scale)
                                radius: Math.round(7 * Colors.scale)
                                color: Colors.surface1
                                border.width: 1
                                border.color: eventTitleInput.activeFocus ? Colors.sky : Colors.overlay

                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: Math.round(8 * Colors.scale)
                                    verticalAlignment: Text.AlignVCenter
                                    text: "Title (e.g. Algorithms lecture)"
                                    color: Colors.subtext0
                                    font.pixelSize: Math.round(11 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    visible: eventTitleInput.text === ""
                                }

                                TextInput {
                                    id: eventTitleInput
                                    anchors.fill: parent
                                    anchors.leftMargin: Math.round(8 * Colors.scale)
                                    anchors.rightMargin: Math.round(8 * Colors.scale)
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: Colors.text
                                    font.pixelSize: Math.round(12 * Colors.scale)
                                    font.family: "Maple Mono NF"
                                    clip: true
                                    onAccepted: root.saveEventForm()
                                }
                            }

                            // Type selector
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(6 * Colors.scale)

                                Repeater {
                                    model: ["lecture", "exam", "meeting", "other"]

                                    Rectangle {
                                        required property string modelData
                                        property bool active: root.newEventType === modelData

                                        Layout.fillWidth: true
                                        implicitHeight: Math.round(24 * Colors.scale)
                                        radius: Math.round(6 * Colors.scale)
                                        color: active ? root.eventTypeColor(modelData) : Colors.surface1
                                        Behavior on color { ColorAnimation { duration: Motion.fast } }

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData
                                            color: active ? Colors.base : Colors.text
                                            font.pixelSize: Math.round(10 * Colors.scale)
                                            font.weight: active ? Font.Bold : Font.Normal
                                            font.family: "Maple Mono NF"
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.newEventType = modelData
                                        }
                                    }
                                }
                            }

                            // Date & Time
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(6 * Colors.scale)

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Math.round(2 * Colors.scale)
                                    Text {
                                        text: "Date (YYYY-MM-DD)"
                                        color: Colors.subtext0
                                        font.pixelSize: Math.round(10 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: Math.round(30 * Colors.scale)
                                        radius: Math.round(6 * Colors.scale)
                                        color: Colors.surface1
                                        border.width: 1
                                        border.color: eventDateInput.activeFocus ? Colors.sky : Colors.overlay

                                        TextInput {
                                            id: eventDateInput
                                            anchors.fill: parent
                                            anchors.leftMargin: Math.round(8 * Colors.scale)
                                            anchors.rightMargin: Math.round(8 * Colors.scale)
                                            verticalAlignment: TextInput.AlignVCenter
                                            color: Colors.text
                                            font.pixelSize: Math.round(12 * Colors.scale)
                                            font.family: "Maple Mono NF"
                                            clip: true
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.preferredWidth: Math.round(90 * Colors.scale)
                                    spacing: Math.round(2 * Colors.scale)
                                    Text {
                                        text: "Time"
                                        color: Colors.subtext0
                                        font.pixelSize: Math.round(10 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: Math.round(30 * Colors.scale)
                                        radius: Math.round(6 * Colors.scale)
                                        color: Colors.surface1
                                        border.width: 1
                                        border.color: eventTimeInput.activeFocus ? Colors.sky : Colors.overlay

                                        TextInput {
                                            id: eventTimeInput
                                            anchors.fill: parent
                                            anchors.leftMargin: Math.round(8 * Colors.scale)
                                            anchors.rightMargin: Math.round(8 * Colors.scale)
                                            verticalAlignment: TextInput.AlignVCenter
                                            color: Colors.text
                                            font.pixelSize: Math.round(12 * Colors.scale)
                                            font.family: "Maple Mono NF"
                                            clip: true
                                        }
                                    }
                                }
                            }

                            // Duration & Notify before
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(6 * Colors.scale)

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Math.round(2 * Colors.scale)
                                    Text {
                                        text: "Duration (min)"
                                        color: Colors.subtext0
                                        font.pixelSize: Math.round(10 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: Math.round(30 * Colors.scale)
                                        radius: Math.round(6 * Colors.scale)
                                        color: Colors.surface1
                                        border.width: 1
                                        border.color: eventDurationInput.activeFocus ? Colors.sky : Colors.overlay

                                        TextInput {
                                            id: eventDurationInput
                                            anchors.fill: parent
                                            anchors.leftMargin: Math.round(8 * Colors.scale)
                                            anchors.rightMargin: Math.round(8 * Colors.scale)
                                            verticalAlignment: TextInput.AlignVCenter
                                            color: Colors.text
                                            font.pixelSize: Math.round(12 * Colors.scale)
                                            font.family: "Maple Mono NF"
                                            clip: true
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: Math.round(2 * Colors.scale)
                                    Text {
                                        text: "Notify (min before)"
                                        color: Colors.subtext0
                                        font.pixelSize: Math.round(10 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: Math.round(30 * Colors.scale)
                                        radius: Math.round(6 * Colors.scale)
                                        color: Colors.surface1
                                        border.width: 1
                                        border.color: eventNotifyInput.activeFocus ? Colors.sky : Colors.overlay

                                        TextInput {
                                            id: eventNotifyInput
                                            anchors.fill: parent
                                            anchors.leftMargin: Math.round(8 * Colors.scale)
                                            anchors.rightMargin: Math.round(8 * Colors.scale)
                                            verticalAlignment: TextInput.AlignVCenter
                                            color: Colors.text
                                            font.pixelSize: Math.round(12 * Colors.scale)
                                            font.family: "Maple Mono NF"
                                            clip: true
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            // Cancel / Save
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Math.round(8 * Colors.scale)

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(7 * Colors.scale)
                                    color: cancelArea.containsMouse ? Colors.overlay : Colors.surface1
                                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Cancel"
                                        color: Colors.text
                                        font.pixelSize: Math.round(11 * Colors.scale)
                                        font.family: "Maple Mono NF"
                                    }
                                    MouseArea {
                                        id: cancelArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.eventFormVisible = false
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: Math.round(30 * Colors.scale)
                                    radius: Math.round(7 * Colors.scale)
                                    color: saveArea.containsMouse ? Colors.sky : Qt.alpha(Colors.sky, 0.85)
                                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Save"
                                        color: Colors.base
                                        font.pixelSize: Math.round(11 * Colors.scale)
                                        font.weight: Font.Bold
                                        font.family: "Maple Mono NF"
                                    }
                                    MouseArea {
                                        id: saveArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.saveEventForm()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
