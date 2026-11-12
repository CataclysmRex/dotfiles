import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking

import "../"
import "../Popups"

RowLayout {
    id: root

    readonly property var wiredDevice: {
        var devs = Networking.devices?.values || [];
        for (var i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].type === DeviceType.Wired) {
                return devs[i];
            }
        }
        return null;
    }

    readonly property var wifiDevice: {
        var devs = Networking.devices?.values || [];
        for (var i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].type === DeviceType.Wifi) {
                return devs[i];
            }
        }
        return null;
    }

    readonly property var activeWifiNetwork: {
        if (!wifiDevice || !wifiDevice.networks) {
            return null;
        }
        var nets = wifiDevice.networks.values || [];
        for (var i = 0; i < nets.length; i++) {
            if (nets[i] && nets[i].connected) {
                return nets[i];
            }
        }
        return null;
    }

    readonly property bool isWiredConnected: wiredDevice !== null && wiredDevice.connected
    readonly property bool isWifiConnected: wifiDevice !== null && wifiDevice.connected
    readonly property bool isDisconnected: !isWiredConnected && !isWifiConnected

    Text {
        Layout.alignment: Qt.AlignVCenter
        color: root.isDisconnected ? Colors.active : Colors.foreground

        font {
            family: "Material Symbols Rounded"
            pixelSize: 20
        }

        text: {
            // 1. Wired takes priority if connected
            if (root.isWiredConnected) {
                return "lan";
            }

            // 2. Wi-Fi connected
            if (root.isWifiConnected) {
                var net = root.activeWifiNetwork;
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

            // 3. Wi-Fi radio disabled
            if (!Networking.wifiEnabled) {
                return "wifi_off";
            }

            // 4. Disconnected
            return "signal_wifi_off";
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            var devs = Networking.devices?.values || [];
            for (var i = 0; i < devs.length; i++) {
                var nets = devs[i].networks?.values || [];
                console.log("Device[" + i + "] (" + devs[i].name + ") networks count:", nets.length);
                if (nets.length > 0) {
                    console.log("Sample Network keys:", Object.keys(nets[0]));
                }
            }
            popup.visible = !popup.visible;
        }
    }

    NetworkControl {
        id: popup
    }
}
