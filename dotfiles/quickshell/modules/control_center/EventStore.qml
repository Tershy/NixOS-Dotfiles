pragma Singleton
import Quickshell
import QtQuick
import QtCore

Singleton {
    id: root

    property var events: []
    property var _notifiedIds: ({})

    property var _settings: Settings {
        category: "ControlCenter"
        location: "file://" + Quickshell.statePath("events.json")
        property string eventsSerialized: "[]"
    }

    Component.onCompleted: loadEvents()

    function _sortEvents(list) {
        return list.slice().sort(function (a, b) {
            return new Date(a.date + "T" + (a.time || "00:00")) - new Date(b.date + "T" + (b.time || "00:00"));
        });
    }

    function loadEvents() {
        try {
            var parsed = JSON.parse(_settings.eventsSerialized);
            events = Array.isArray(parsed) ? _sortEvents(parsed) : [];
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
        if (event.notifyBefore === undefined || event.notifyBefore === null)
            event.notifyBefore = 0;

        var next = events.slice();
        next.push(event);
        events = _sortEvents(next);
        saveEvents();
    }

    function removeEvent(id) {
        var next = events.filter(function (e) {
            return e.id !== id;
        });
        if (next.length === events.length)
            return false;
        events = next;
        saveEvents();
        return true;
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
        if (limit !== undefined)
            upcoming = upcoming.slice(0, limit);
        return upcoming;
    }

    function formatDate(year, monthZeroBased, day) {
        return year + "-" + String(monthZeroBased + 1).padStart(2, "0") + "-" + String(day).padStart(2, "0");
    }

    function todayString() {
        var now = new Date();
        return formatDate(now.getFullYear(), now.getMonth(), now.getDate());
    }

    // Check every 30s for upcoming event reminders
    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            var nowMs = Date.now();
            for (var i = 0; i < root.events.length; i++) {
                var ev = root.events[i];
                var notifyMin = Number(ev.notifyBefore) || 0;
                if (notifyMin <= 0 || root._notifiedIds[ev.id])
                    continue;

                var evMs = new Date(ev.date + "T" + (ev.time || "00:00")).getTime();
                if (isNaN(evMs))
                    continue;

                var triggerMs = evMs - notifyMin * 60000;
                if (nowMs >= triggerMs && nowMs <= evMs + 60000) {
                    root._notifiedIds[ev.id] = true;
                    Quickshell.execDetached([
                        "notify-send",
                        ev.title || "Upcoming event",
                        (ev.time || "") + " (" + (ev.type || "event") + ")"
                    ]);
                }
            }
        }
    }
}
