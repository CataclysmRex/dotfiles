import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

import "../"
import "../Popups"

RowLayout {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter

    readonly property bool isEnabled: adapter !== null && adapter.enabled

    readonly property bool hasConnectedDevice: {
        if (!isEnabled || !adapter.devices) {
            return false;
        }
        var devs = adapter.devices.values || [];
        for (var i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].connected) {
                return true;
            }
        }
        return false;
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        color: root.isEnabled ? (root.hasConnectedDevice ? Colors.accent : Colors.foreground) : Colors.active

        font {
            family: "Material Symbols Rounded"
            pixelSize: 20
        }

        text: {
            if (!root.isEnabled) {
                return "bluetooth_disabled";
            }
            if (root.hasConnectedDevice) {
                return "bluetooth_connected";
            }
            return "bluetooth";
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            console.log("=== BLUETOOTH DEBUG ===");
            console.log("defaultAdapter:", Bluetooth.defaultAdapter);
            var adapters = Bluetooth.adapters?.values || [];
            console.log("Adapters count:", adapters.length);
            if (adapters.length > 0) {
                console.log("Adapter[0] keys:", Object.keys(adapters[0]));
            }
            var devs = Bluetooth.devices?.values || [];
            console.log("Global Devices count:", devs.length);
            if (devs.length > 0) {
                console.log("Device[0] keys:", Object.keys(devs[0]));
            }
            popup.visible = !popup.visible;
        }
    }

    BluetoothControl {
        id: popup
    }
}
