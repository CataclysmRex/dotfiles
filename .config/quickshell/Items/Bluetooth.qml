import QtQuick
import Quickshell
import Quickshell.Bluetooth
import "../"
import "../Components"
import "../Popups"

BarButton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool isEnabled: adapter !== null && adapter.enabled
    readonly property bool hasConnectedDevice: {
        if (!isEnabled || !adapter.devices)
            return false;
        var devs = adapter.devices.values || [];
        for (var i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].connected)
                return true;
        }
        return false;
    }

    icon: !isEnabled ? "bluetooth_disabled" : (hasConnectedDevice ? "bluetooth_connected" : "bluetooth")
    iconColor: isEnabled ? (hasConnectedDevice ? Colors.accent : Colors.foreground) : Colors.active
    active: popup.visible
    onClicked: popup.visible = !popup.visible

    BluetoothControl {
        id: popup
    }
}
