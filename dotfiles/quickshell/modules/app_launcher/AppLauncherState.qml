// modules/app_launcher/AppLauncherState.qml

pragma Singleton
import Quickshell
import QtQuick
import QtCore

Singleton {
    id: root

    property bool launcherVisible: false
    property var recentIds: []

   property var _settings: Settings {
       category: "AppLauncher"
       location: "file://" + Quickshell.statePath("app-launcher.ini")
       property string recentIdsSerialized: "[]"
   }


    Component.onCompleted: {
        try {
            var parsed = JSON.parse(_settings.recentIdsSerialized);
            recentIds = Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            console.warn("[AppLauncherState] failed to parse recentIds:", e);
            recentIds = [];
        }
    }

    function toggle() {
        launcherVisible = !launcherVisible;
    }

    function show() {
        launcherVisible = true;
    }

    function hide() {
        launcherVisible = false;
    }

    function recordLaunch(id) {
        var list = recentIds.slice();
        var idx = list.indexOf(id);

        if (idx !== -1)
            list.splice(idx, 1);
        list.unshift(id);

        if (list.length > 12)
            list = list.slice(0, 12);

        recentIds = list;
        _settings.recentIdsSerialized = JSON.stringify(list);
    }

    function clearRecents() {
        recentIds = [];
        _settings.recentIdsSerialized = "[]";
    }
}
