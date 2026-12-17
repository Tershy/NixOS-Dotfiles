pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import QtCore

Singleton {
    id: root

    property string currentWallpaper: ""
    property var wallpapers: []
    property string scanError: ""
    property string schemeType: "scheme-vibrant"
    property bool pickerVisible: false

    // Persistent settings — survive restarts without homerebuild.
    property var _wallpaperSettings: Settings {
        category: "Wallpaper"
        location: "file://" + Quickshell.statePath("wallpaper.ini")
        property string currentWallpaperSerialized: ""
        property string schemeTypeSerialized: "scheme-vibrant"
    }

    Component.onCompleted: {
        scanWallpapers();
        schemeType = _wallpaperSettings.schemeTypeSerialized;
        currentWallpaper = _wallpaperSettings.currentWallpaperSerialized;
    }

    function togglePicker() {
        if (pickerVisible) {
            hidePicker();
        } else {
            showPicker();
        }
    }

    function showPicker() {
        scanWallpapers();
        pickerVisible = true;
    }

    function hidePicker() {
        pickerVisible = false;
    }

    function setWallpaper(path) {
        root.currentWallpaper = path;
        _wallpaperSettings.currentWallpaperSerialized = path;

        setWallpaperProcess.command = [
            "awww", "img", path,
            "--transition-type", "wipe",
            "--transition-duration", "1"
        ];
        setWallpaperProcess.running = true;

        matugenProcess.command = [
            "matugen", "image", path, "-t", root.schemeType,
            "--source-color-index", "0"
        ];
        matugenProcess.running = true;
    }

    function setSchemeType(scheme) {
        if (scheme === root.schemeType)
            return;
        root.schemeType = scheme;
        _wallpaperSettings.schemeTypeSerialized = scheme;
    }

    function scanWallpapers() {
        if (scanProcess.running)
            return;
        root.wallpapers = [];
        scanProcess.running = true;
    }

    Process {
        id: setWallpaperProcess
    }

    Process {
        id: matugenProcess
    }

    Process {
        id: scanProcess
        command: ["sh", "-c", "find -L ~/Pictures/Wallpapers -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.png' -o -iname '*.webp' \\)"]
        stdout: SplitParser {
            onRead: data => {
                let trimmed = data.trim();
                if (trimmed.length > 0 && !root.wallpapers.includes(trimmed)) {
                    root.wallpapers.push(trimmed);
                    root.wallpapersChanged();
                }
            }
        }
        stderr: SplitParser {
            onRead: data => {
                root.scanError = data.trim();
            }
        }
        onExited: (exitCode, exitStatus) => {
            root.wallpapers.sort();
            root.wallpapersChanged();
            if (exitCode !== 0)
                root.scanError = "Failed to scan wallpapers (exit code " + exitCode + ")";
            else
                root.scanError = "";
        }
    }
}
