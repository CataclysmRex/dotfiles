import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking
import "../"
import "../Components"

BasePopup {
    id: root

    // Track which SSID currently has the inline password input open
    property string activeSsid: ""
    property bool showWifiNetworks: true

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

    // Sort Wi-Fi networks: connected first, then known, then by signal strength
    readonly property var sortedWifiNetworks: {
        if (!wifiDevice || !wifiDevice.networks) {
            return [];
        }
        var list = (wifiDevice.networks.values || []).slice();
        list.sort(function (a, b) {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            if (a.known !== b.known)
                return a.known ? -1 : 1;
            return (b.signalStrength || 0) - (a.signalStrength || 0);
        });
        return list;
    }

    // Trigger a scan whenever the popup opens
    onVisibleChanged: {
        if (visible && wifiDevice && Networking.wifiEnabled) {
            wifiDevice.scannerEnabled = true;
        }
        if (!visible) {
            root.activeSsid = "";
        }
    }

    ColumnLayout {
        spacing: 12
        Layout.preferredWidth: 300

        // ==========================================
        // 1. WIRED SECTION (Only shown if wired hardware exists)
        // ==========================================
        ColumnLayout {
            visible: root.wiredDevice !== null
            spacing: 6
            Layout.fillWidth: true

            Text {
                text: "ETHERNET"
                color: Colors.foreground
                font.pixelSize: 11
                font.bold: true
                opacity: 0.6
            }

            RowLayout {
                spacing: 6
                Layout.fillWidth: true

                MenuButton {
                    Layout.fillWidth: true
                    icon: (root.wiredDevice && root.wiredDevice.connected) ? "lan" : "settings_ethernet"
                    label: root.wiredDevice ? (root.wiredDevice.name + (root.wiredDevice.connected ? " (Connected)" : " (Unplugged)")) : "Ethernet"
                    textColor: (root.wiredDevice && root.wiredDevice.connected) ? Colors.accent : Colors.foreground
                }

                // Disconnect button when wired is active
                Rectangle {
                    visible: root.wiredDevice !== null && root.wiredDevice.connected
                    implicitWidth: 28
                    implicitHeight: 28
                    radius: 6
                    color: wiredDiscMouse.containsMouse ? Colors.accent : "transparent"

                    MouseArea {
                        id: wiredDiscMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.wiredDevice.disconnect()
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "link_off"
                        color: wiredDiscMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 16
                    }
                }
            }
        }

        Rectangle {
            visible: root.wiredDevice !== null && root.wifiDevice !== null
            Layout.fillWidth: true
            implicitHeight: 1
            color: Colors.accent
            opacity: 0.25
        }

        // ==========================================
        // 2. WI-FI SECTION
        // ==========================================
        ColumnLayout {
            visible: root.wifiDevice !== null
            spacing: 6
            Layout.fillWidth: true

            // Header with Scan & Radio Toggle
            RowLayout {
                spacing: 6
                Layout.fillWidth: true

                Text {
                    text: "WI-FI"
                    color: Colors.foreground
                    font.pixelSize: 11
                    font.bold: true
                    opacity: 0.6
                }

                Item {
                    Layout.fillWidth: true
                }

                // Rescan Button
                Rectangle {
                    visible: Networking.wifiEnabled
                    implicitWidth: 22
                    implicitHeight: 22
                    radius: 4
                    color: scanMouse.containsMouse ? Colors.accent : "transparent"

                    MouseArea {
                        id: scanMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.wifiDevice) {
                                root.wifiDevice.scannerEnabled = false;
                                root.wifiDevice.scannerEnabled = true;
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "refresh"
                        color: scanMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 15
                    }
                }

                // Wi-Fi Radio Power Toggle
                Rectangle {
                    implicitWidth: 22
                    implicitHeight: 22
                    radius: 4
                    color: wifiToggleMouse.containsMouse ? Colors.accent : "transparent"

                    MouseArea {
                        id: wifiToggleMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Networking.wifiEnabled = !Networking.wifiEnabled;
                            root.activeSsid = "";
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: Networking.wifiEnabled ? "wifi" : "wifi_off"
                        color: wifiToggleMouse.containsMouse ? Colors.sectionBackground : (Networking.wifiEnabled ? Colors.accent : Colors.foreground)
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 15
                    }
                }
            }

            // Disabled State Notice
            Text {
                visible: !Networking.wifiEnabled
                text: "Wi-Fi is turned off"
                color: Colors.foreground
                opacity: 0.5
                font.pixelSize: 12
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            // Available Networks List
            ColumnLayout {
                visible: Networking.wifiEnabled
                spacing: 4
                Layout.fillWidth: true

                Repeater {
                    model: root.sortedWifiNetworks

                    ColumnLayout {
                        id: netDelegate
                        required property var modelData
                        spacing: 4
                        Layout.fillWidth: true

                        RowLayout {
                            spacing: 4
                            Layout.fillWidth: true

                            MenuButton {
                                Layout.fillWidth: true
                                icon: {
                                    var s = netDelegate.modelData.signalStrength || 0;
                                    if (s > 0.75)
                                        return "signal_wifi_4_bar";
                                    if (s > 0.50)
                                        return "network_wifi_3_bar";
                                    if (s > 0.25)
                                        return "network_wifi_2_bar";
                                    return "network_wifi_1_bar";
                                }
                                label: netDelegate.modelData.name || "Hidden Network"
                                textColor: netDelegate.modelData.connected ? Colors.accent : Colors.foreground

                                onClicked: {
                                    var net = netDelegate.modelData;
                                    if (net.connected) {
                                        net.disconnect();
                                    } else if (net.known || !net.security) {
                                        net.connect();
                                        root.activeSsid = "";
                                    } else {
                                        root.activeSsid = (root.activeSsid === net.name) ? "" : net.name;
                                    }
                                }
                            }

                            // Forget Network Button (Shown for saved/known networks)
                            Rectangle {
                                visible: netDelegate.modelData.known
                                implicitWidth: 26
                                implicitHeight: 26
                                radius: 6
                                color: forgetMouse.containsMouse ? Colors.accent : "transparent"

                                MouseArea {
                                    id: forgetMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (root.activeSsid === netDelegate.modelData.name) {
                                            root.activeSsid = "";
                                        }
                                        netDelegate.modelData.forget();
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "delete"
                                    color: forgetMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                                    opacity: forgetMouse.containsMouse ? 1.0 : 0.7
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 15
                                }
                            }
                        }

                        // Inline Password Prompt for Unknown Secured Networks
                        RowLayout {
                            visible: root.activeSsid === netDelegate.modelData.name
                            spacing: 6
                            Layout.fillWidth: true
                            Layout.leftMargin: 8
                            Layout.rightMargin: 8

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 30
                                radius: 6
                                color: "transparent"
                                border.width: 1
                                border.color: Colors.accent

                                TextInput {
                                    id: passInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    verticalAlignment: Text.AlignVCenter
                                    color: Colors.foreground
                                    font.pixelSize: 12
                                    echoMode: TextInput.Password
                                    clip: true

                                    onVisibleChanged: {
                                        if (visible) {
                                            text = "";
                                            forceActiveFocus();
                                        }
                                    }

                                    Text {
                                        anchors.fill: parent
                                        verticalAlignment: Text.AlignVCenter
                                        text: "Password..."
                                        color: Colors.foreground
                                        opacity: 0.4
                                        font.pixelSize: 12
                                        visible: !passInput.text && !passInput.activeFocus
                                    }

                                    onAccepted: {
                                        netDelegate.modelData.connectWithPsk(passInput.text);
                                        root.activeSsid = "";
                                    }
                                }
                            }

                            Rectangle {
                                implicitWidth: 30
                                implicitHeight: 30
                                radius: 6
                                color: Colors.accent

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        netDelegate.modelData.connectWithPsk(passInput.text);
                                        root.activeSsid = "";
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "arrow_forward"
                                    color: Colors.sectionBackground
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 16
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
