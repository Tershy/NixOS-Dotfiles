// modules/pomodoro/PomodoroState.qml
pragma Singleton
import QtQuick
import QtCore
import Quickshell

Singleton {
    id: root

    property bool popupVisible: false
    property bool running: false
    property int totalSeconds: 25 * 60
    property int remainingSeconds: 25 * 60

    readonly property var presets: [5, 10, 15, 25, 45, 60]

    readonly property string formattedTime: {
        const mins = Math.floor(remainingSeconds / 60);
        const secs = remainingSeconds % 60;
        return String(mins).padStart(2, "0") + ":" + String(secs).padStart(2, "0");
    }

    readonly property real progress: totalSeconds > 0 ? remainingSeconds / totalSeconds : 0
    readonly property bool isActiveOrPaused: running || (remainingSeconds > 0 && remainingSeconds < totalSeconds)

    Settings {
        id: pomodoroSettings
        category: "Pomodoro"
        location: "file://" + Quickshell.statePath("pomodoro.ini")
        property int savedMinutes: 25
    }

    Component.onCompleted: {
        const mins = Math.max(1, Math.min(180, pomodoroSettings.savedMinutes || 25));
        totalSeconds = mins * 60;
        remainingSeconds = totalSeconds;
    }

    function togglePopup() {
        popupVisible = !popupVisible;
    }

    function start() {
        if (remainingSeconds <= 0)
            remainingSeconds = totalSeconds;
        running = true;
    }

    function pause() {
        running = false;
    }

    function toggleRunning() {
        if (running)
            pause();
        else
            start();
    }

    function reset() {
        running = false;
        remainingSeconds = totalSeconds;
    }

    function setDurationMinutes(minutes) {
        const clamped = Math.max(1, Math.min(180, Math.round(minutes)));
        running = false;
        totalSeconds = clamped * 60;
        remainingSeconds = totalSeconds;
        pomodoroSettings.savedMinutes = clamped;
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running

        onTriggered: {
            if (root.remainingSeconds > 1) {
                root.remainingSeconds -= 1;
            } else {
                root.remainingSeconds = 0;
                root.running = false;
                Quickshell.execDetached([
                    "notify-send",
                    "Pomodoro complete",
                    Math.round(root.totalSeconds / 60) + " min session finished"
                ]);
            }
        }
    }
}
