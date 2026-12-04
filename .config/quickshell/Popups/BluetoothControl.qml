import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import "../"
import "../Components"

BasePopup {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter || (Bluetooth.adapters?.values?.[0] || null)
    readonly property bool isEnabled: adapter !== null && adapter.enabled

    // Track a device currently waiting to finish pairing so we can auto-connect it
    property var pendingConnectDevice: null

    readonly property var sortedDevices: {
        if (!adapter || !adapter.devices) {
            return [];
        }
        var list = (adapter.devices.values || []).slice();
        list.sort(function (a, b) {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            var aPaired = a.paired || a.trusted || false;
            var bPaired = b.paired || b.trusted || false;
            if (aPaired !== bPaired)
                return aPaired ? -1 : 1;
            return (a.name || a.address || "").localeCompare(b.name || b.address || "");
        });
        return list;
    }

    onVisibleChanged: {
        if (!adapter)
            return;
        if (visible && adapter.enabled) {
            adapter.discovering = true;
        } else if (!visible && adapter.discovering) {
            adapter.discovering = false;
        }
    }

    // Watch the device being paired and trigger connect() once pairing succeeds
    Connections {
        target: root.pendingConnectDevice
        ignoreUnknownSignals: true

        function onPairedChanged() {
            var dev = root.pendingConnectDevice;
            if (dev && dev.paired && !dev.connected) {
                dev.trusted = true;
                dev.connect();
                root.pendingConnectDevice = null;
            }
        }

        function onPairingChanged() {
            var dev = root.pendingConnectDevice;
            if (dev && !dev.pairing && !dev.paired) {
                // Pairing failed or was cancelled
                root.pendingConnectDevice = null;
            }
        }
    }

    ColumnLayout {
        spacing: 12
        Layout.preferredWidth: 300

        // ==========================================
        // 1. HEADER & CONTROLS
        // ==========================================
        ColumnLayout {
            spacing: 6
            Layout.fillWidth: true

            RowLayout {
                spacing: 6
                Layout.fillWidth: true

                Text {
                    text: "BLUETOOTH"
                    color: Colors.foreground
                    font.pixelSize: 11
                    font.bold: true
                    opacity: 0.6
                }

                Item {
                    Layout.fillWidth: true
                }

                // Discovery / Scan Toggle Button
                Rectangle {
                    visible: root.isEnabled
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
                            if (root.adapter) {
                                root.adapter.discovering = !root.adapter.discovering;
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: (root.adapter && root.adapter.discovering) ? "sync" : "refresh"
                        color: scanMouse.containsMouse ? Colors.sectionBackground : ((root.adapter && root.adapter.discovering) ? Colors.accent : Colors.foreground)
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 15
                    }
                }

                // Adapter Power Toggle
                Rectangle {
                    visible: root.adapter !== null
                    implicitWidth: 22
                    implicitHeight: 22
                    radius: 4
                    color: btToggleMouse.containsMouse ? Colors.accent : "transparent"

                    MouseArea {
                        id: btToggleMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.adapter) {
                                root.adapter.enabled = !root.adapter.enabled;
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: root.isEnabled ? "bluetooth" : "bluetooth_disabled"
                        color: btToggleMouse.containsMouse ? Colors.sectionBackground : (root.isEnabled ? Colors.accent : Colors.foreground)
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 15
                    }
                }
            }

            // Disabled State Notice
            Text {
                visible: !root.isEnabled
                text: "Bluetooth is turned off"
                color: Colors.foreground
                opacity: 0.5
                font.pixelSize: 12
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            // Empty Device List Notice
            Text {
                visible: root.isEnabled && root.sortedDevices.length === 0
                text: (root.adapter && root.adapter.discovering) ? "Scanning for devices..." : "No devices found"
                color: Colors.foreground
                opacity: 0.5
                font.pixelSize: 12
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            // ==========================================
            // 2. DEVICES LIST
            // ==========================================
            ColumnLayout {
                visible: root.isEnabled && root.sortedDevices.length > 0
                spacing: 4
                Layout.fillWidth: true

                Repeater {
                    model: root.sortedDevices

                    RowLayout {
                        id: devDelegate
                        required property var modelData
                        spacing: 4
                        Layout.fillWidth: true

                        MenuButton {
                            Layout.fillWidth: true
                            icon: {
                                if (devDelegate.modelData.pairing)
                                    return "sync";
                                if (devDelegate.modelData.connected)
                                    return "bluetooth_connected";
                                if (devDelegate.modelData.paired)
                                    return "bluetooth";
                                return "bluetooth_searching";
                            }
                            label: {
                                var name = devDelegate.modelData.name || devDelegate.modelData.address || "Unknown Device";
                                if (devDelegate.modelData.pairing)
                                    return name + " (Pairing...)";
                                if (devDelegate.modelData.connected && devDelegate.modelData.batteryAvailable) {
                                    return name + " (" + Math.round(devDelegate.modelData.battery * 100) + "%)";
                                }
                                return name;
                            }
                            textColor: devDelegate.modelData.connected ? Colors.accent : Colors.foreground

                            onClicked: {
                                var dev = devDelegate.modelData;
                                if (dev.pairing) {
                                    dev.cancelPair();
                                    if (root.pendingConnectDevice === dev) {
                                        root.pendingConnectDevice = null;
                                    }
                                    return;
                                }

                                if (dev.connected) {
                                    dev.disconnect();
                                } else if (dev.paired) {
                                    dev.trusted = true;
                                    dev.connect();
                                } else {
                                    if (root.adapter && root.adapter.discovering) {
                                        root.adapter.discovering = false;
                                    }
                                    // Mark trusted BEFORE pairing so BlueZ accepts the audio profile automatically
                                    dev.trusted = true;
                                    root.pendingConnectDevice = dev;
                                    dev.pair();
                                }
                            }
                        }

                        // Forget / Unpair Device Button
                        Rectangle {
                            visible: devDelegate.modelData.paired || false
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
                                    devDelegate.modelData.forget();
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
                }
            }
        }
    }
}
