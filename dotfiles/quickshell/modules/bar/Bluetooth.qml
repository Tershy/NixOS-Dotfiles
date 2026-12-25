// modules/bar/Bluetooth.qml

import Quickshell
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import qs.config

Item {
    id: root

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btEnabled: !!adapter && adapter.enabled

    // Reactive list of currently connected devices across all adapters.
    readonly property var connectedDevices: {
        const list = [];
        const devs = Bluetooth.devices.values;
        for (let i = 0; i < devs.length; i++) {
            const dev = devs[i];
            if (dev && dev.connected)
                list.push(dev);
        }
        return list;
    }

    readonly property bool hasConnected: root.btEnabled && root.connectedDevices.length > 0

    readonly property string icon: {
        if (!root.btEnabled)
            return String.fromCodePoint(0xF00B2); // nf-md-bluetooth_off
        if (root.hasConnected)
            return String.fromCodePoint(0xF00B1); // nf-md-bluetooth_connect
        return String.fromCodePoint(0xF00AF);     // nf-md-bluetooth
    }

    readonly property string label: {
        if (!root.btEnabled)
            return "off";
        if (!root.hasConnected)
            return "";

        return root.connectedDevices.map(dev => {
            const name = dev.name && dev.name.length > 0 ? dev.name : dev.address;
            if (dev.batteryAvailable)
                return name + " " + Math.round(dev.battery * 100) + "%";
            return name;
        }).join(", ");
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: Math.round(6 * Colors.scale)

        Text {
            text: root.icon
            color: root.btEnabled ? Colors.blue : Colors.surface1

            font {
                family: "Maple Mono NF"
                pixelSize: Math.round(14 * Colors.scale)
            }
        }

        Text {
            visible: root.label.length > 0
            text: root.label
            color: Colors.text
            elide: Text.ElideRight
            Layout.maximumWidth: Math.round(240 * Colors.scale)

            font {
                family: "Maple Mono NF"
                weight: 650
                pixelSize: Math.round(13 * Colors.scale)
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Quickshell.execDetached(["kitty", "--listen-on", "unix:/tmp/kitty-{kitty_pid}", "-e", "bluetui"]);
        }
    }
}
