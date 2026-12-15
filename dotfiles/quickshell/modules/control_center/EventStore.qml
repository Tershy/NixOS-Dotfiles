pragma Singleton
import Quickshell
import QtQuick
import QtCore

Singleton {
    id: root

    property var events: []

    property var _settings: Settings {
        category: "ControlCenter"
        location: "file://" + Quickshell.statePath("events.json")
        property string eventsSerialized: "[]"
    }

    Component.onCompleted: {
        loadEvents();
    }

    function loadEvents() {
        try {
            events = JSON.parse(_settings.eventsSerialized);
            if (!Array.isArray(events))
                events = [];
        } catch (e) {
            console.warn("[EventStore] failed to parse events.json:", e);
            events = [];
        }
    }

    function saveEvents() {
        _settings.eventsSerialized = JSON.stringify(events);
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
        return events.filter(function (e) {
            return e.date === dateStr;
        });
    }

    function getUpcomingEvents(limit) {
        var now = new Date();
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

}
