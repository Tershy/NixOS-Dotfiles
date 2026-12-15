//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import qs.modules.frame
import qs.modules.bar
import qs.modules.app_launcher
import qs.modules.wallpaper
import qs.modules.control_center
import qs.modules.popup

ShellRoot {
    
    ScreenFrame {}
    Bar {}
    AppLauncher {}
    WallpaperPicker {}
    PopupHost{}
    ControlCenter {
        id: controlCenter
    }

    // Existing launcher IPC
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

    // Control Center IPC
    IpcHandler {
        target: "controlCenter"

        function toggle(): void {
            controlCenter.toggleVisibility();
        }

        function show(): void {
            controlCenter.controlCenterVisible = true;
        }

        function hide(): void {
            controlCenter.controlCenterVisible = false;
        }
    }

    // Existing launcher IPC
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

    // NEW: Wallpaper Picker IPC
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
}
