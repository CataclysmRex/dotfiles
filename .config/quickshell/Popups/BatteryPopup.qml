import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import "../"
import "../Components"
import "../Services"

BasePopup {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool isCharging: device && device.state === UPowerDeviceState.Charging
    readonly property bool isFull: device && device.state === UPowerDeviceState.FullyCharged
    readonly property real pct: device ? Math.round(device.percentage * 100) : 0

    function formatDuration(seconds) {
        if (!seconds || seconds <= 0)
            return "Calculating...";
        var hrs = Math.floor(seconds / 3600);
        var mins = Math.floor((seconds % 3600) / 60);
        if (hrs > 0)
            return hrs + "h " + mins + "m";
        return mins + "m";
    }

    ColumnLayout {
        Layout.preferredWidth: 240
        Layout.minimumWidth: 240
        spacing: 12

        // ==========================================
        // 1. HEADER (Status + Percentage)
        // ==========================================
        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: {
                    if (!root.device)
                        return "No Battery";
                    if (root.isFull)
                        return "Fully Charged";
                    if (root.isCharging)
                        return "Charging";
                    return "On Battery";
                }
                color: Colors.foreground
                font.pixelSize: 14
                font.weight: Font.Bold
            }

            Text {
                text: root.pct + "%"
                color: root.isCharging ? Colors.accent : Colors.foreground
                font.pixelSize: 14
                font.weight: Font.Bold
            }
        }

        // ==========================================
        // 2. BATTERY PROGRESS BAR
        // ==========================================
        Rectangle {
            Layout.fillWidth: true
            height: 8
            radius: 4
            color: Colors.hoverBackground

            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, root.pct / 100))
                height: parent.height
                radius: 4
                color: {
                    if (root.isCharging || root.isFull)
                        return Colors.accent;
                    if (root.pct <= 20)
                        return Colors.active;
                    return Colors.foreground;
                }
            }
        }

        // ==========================================
        // 3. TIME REMAINING & POWER DRAW
        // ==========================================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 6

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: root.isCharging ? "Time to full" : "Time remaining"
                    color: Colors.foreground
                    opacity: 0.7
                    font.pixelSize: 12
                }

                Text {
                    text: {
                        if (root.isFull)
                            return "Charged";
                        var secs = root.isCharging ? root.device.timeToFull : root.device.timeToEmpty;
                        return root.formatDuration(secs);
                    }
                    color: Colors.foreground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            RowLayout {
                visible: root.device && root.device.changeRate > 0
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: root.isCharging ? "Charging rate" : "Power draw"
                    color: Colors.foreground
                    opacity: 0.7
                    font.pixelSize: 12
                }

                Text {
                    text: (root.device ? root.device.changeRate.toFixed(1) : "0.0") + " W"
                    color: Colors.foreground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }

        // ==========================================
        // 4. BRIGHTNESS SLIDER
        // ==========================================
        ColumnLayout {
            visible: BrightnessService.available
            Layout.fillWidth: true
            Layout.topMargin: 2
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: {
                        if (BrightnessService.percentage > 66)
                            return "brightness_high";
                        if (BrightnessService.percentage > 33)
                            return "brightness_medium";
                        return "brightness_low";
                    }
                    color: Colors.foreground
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 16
                }

                Text {
                    Layout.fillWidth: true
                    text: "Brightness"
                    color: Colors.foreground
                    opacity: 0.7
                    font.pixelSize: 12
                }

                Text {
                    text: BrightnessService.percentage + "%"
                    color: Colors.foreground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            Item {
                id: sliderTrack
                Layout.fillWidth: true
                height: 20

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 8
                    radius: 4
                    color: Colors.hoverBackground

                    Rectangle {
                        width: parent.width * Math.max(0.01, Math.min(1, BrightnessService.percentage / 100))
                        height: parent.height
                        radius: 4
                        color: Colors.accent
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor

                    function updateFromMouse(mouseX) {
                        var ratio = Math.max(0.01, Math.min(1, mouseX / sliderTrack.width));
                        BrightnessService.setPercentage(ratio * 100);
                    }

                    onPressed: mouse => updateFromMouse(mouse.x)
                    onPositionChanged: mouse => {
                        if (pressed)
                            updateFromMouse(mouse.x);
                    }
                }
            }
        }
    }
}
