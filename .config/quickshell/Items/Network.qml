import QtQuick
import Quickshell
import Quickshell.Networking
import "../"
import "../Components"
import "../Popups"

BarButton {
    id: root

    readonly property var wiredDevice: {
        var devs = Networking.devices?.values || [];
        for (var i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].type === DeviceType.Wired)
                return devs[i];
        }
        return null;
    }

    readonly property var wifiDevice: {
        var devs = Networking.devices?.values || [];
        for (var i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].type === DeviceType.Wifi)
                return devs[i];
        }
        return null;
    }

    readonly property var activeWifiNetwork: {
        if (!wifiDevice || !wifiDevice.networks)
            return null;
        var nets = wifiDevice.networks.values || [];
        for (var i = 0; i < nets.length; i++) {
            if (nets[i] && nets[i].connected)
                return nets[i];
        }
        return null;
    }

    readonly property bool isWiredConnected: wiredDevice !== null && wiredDevice.connected
    readonly property bool isWifiConnected: wifiDevice !== null && wifiDevice.connected
    readonly property bool isDisconnected: !isWiredConnected && !isWifiConnected

    iconColor: isDisconnected ? Colors.active : Colors.foreground
    icon: {
        if (isWiredConnected)
            return "lan";
        if (isWifiConnected) {
            var net = activeWifiNetwork;
            if (net && net.signalStrength !== undefined) {
                var strength = net.signalStrength;
                if (strength > 0.75)
                    return "signal_wifi_4_bar";
                if (strength > 0.50)
                    return "network_wifi_3_bar";
                if (strength > 0.25)
                    return "network_wifi_2_bar";
                return "network_wifi_1_bar";
            }
            return "wifi";
        }
        if (!Networking.wifiEnabled)
            return "wifi_off";
        return "signal_wifi_off";
    }

    active: popup.visible
    onClicked: popup.visible = !popup.visible

    NetworkControl {
        id: popup
    }
}
