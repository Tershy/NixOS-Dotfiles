pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import QtCore

Singleton {
    id: root

    property var events: []
    property string statePath: Quickshell.statePath("events.json")

    Component.onCompleted: {
        loadEvents();
    }

    function loadEvents() {
        var file = new File(statePath);
        if (file.exists) {
            file.open(File.ReadOnly);
            var text = file.read(0);
            file.close();
            try {
                events = JSON.parse(text);
                if (!Array.isArray(events))
                    events = [];
            } catch (e) {
                console.warn("[EventStore] failed to parse events.json:", e);
                events = [];
            }
        } else {
            events = [];
        }
        eventsChanged();
    }

    function saveEvents() {
        var file = new File(statePath);
        file.open(File.WriteOnly | File.Truncate);
        file.write(JSON.stringify(events, null, 2));
        file.close();
        eventsChanged();
    }

    function addEvent(event) {
        if (!event.id)
            event.id = Date.now().toString();
        if (!event.notifyBefore)
            event.notifyBefore = 0;
        events.push(event);
        events.sort(function (a, b) {
            return new Date(a.date + "T" + (a.time || "00:00")) - new Date(b.date + "T" + (b.time || "00:00"));
        });
        saveEvents();
    }

    function editEvent(id, updated) {
        for (var i = 0; i < events.length; i++) {
            if (events[i].id === id) {
                events[i] = updated;
                events[i].id = id;
                events.sort(function (a, b) {
                    return new Date(a.date + "T" + (a.time || "00:00")) - new Date(b.date + "T" + (b.time || "00:00"));
                });
                saveEvents();
                return true;
            }
        }
        return false;
    }

    function removeEvent(id) {
        var idx = -1;
        for (var i = 0; i < events.length; i++) {
            if (events[i].id === id) {
                idx = i;
                break;
            }
        }
        if (idx >= 0) {
            events.splice(idx, 1);
            saveEvents();
            return true;
        }
        return false;
    }

    function getEventsForDate(dateStr) {
        // dateStr is "YYYY-MM-DD"
        return events.filter(function (e) {
            return e.date === dateStr;
        });
    }

    function getUpcomingEvents(limit) {
        var now = new Date();
        var todayStr = now.getFullYear() + "-" + String(now.getMonth() + 1).padStart(2, "0") + "-" + String(now.getDate()).padStart(2, "0");
        var upcoming = events.filter(function (e) {
            var evDate = new Date(e.date + "T" + (e.time || "00:00"));
            return evDate >= now;
        });
        upcoming.sort(function (a, b) {
            return new Date(a.date + "T" + (a.time || "00:00")) - new Date(b.date + "T" + (b.time || "00:00"));
        });
        if (limit !== undefined)
            upcoming = upcoming.slice(0, limit);
        return upcoming;
    }

    function getTodaysEvents() {
        var now = new Date();
        var todayStr = now.getFullYear() + "-" + String(now.getMonth() + 1).padStart(2, "0") + "-" + String(now.getDate()).padStart(2, "0");
        return getEventsForDate(todayStr);
    }

    signal eventsChanged
}
