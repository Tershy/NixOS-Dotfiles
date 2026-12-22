//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import qs.modules.frame
import qs.modules.bar
import qs.modules.app_launcher
import qs.modules.wallpaper
import qs.modules.control_center
import qs.modules.pomodoro
import qs.modules.popup

ShellRoot {
    ScreenFrame {}
    Bar {}
    AppLauncher {}
    WallpaperPicker {}
    PopupHost {}
    ControlCenter {
        id: controlCenter
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            AppLauncherState.toggle();
        }

        function show(): void {
            AppLauncherState.show();
        }

        function hide(): void {
            AppLauncherState.hide();
        }
    }

    IpcHandler {
        target: "controlCenter"

        function toggle(): void {
            controlCenter.toggleVisibility();
        }

        function show(): void {
            controlCenter.show();
        }

        function hide(): void {
            controlCenter.hide();
        }
    }

    IpcHandler {
        target: "WallpaperState"

        function togglePicker(): void {
            WallpaperState.togglePicker();
        }

        function showPicker(): void {
            WallpaperState.showPicker();
        }

        function hidePicker(): void {
            WallpaperState.hidePicker();
        }
    }

    IpcHandler {
        target: "pomodoro"

        function toggle(): void {
            PomodoroState.togglePopup();
        }

        function start(): void {
            PomodoroState.start();
        }

        function pause(): void {
            PomodoroState.pause();
        }

        function reset(): void {
            PomodoroState.reset();
        }
    }
}
