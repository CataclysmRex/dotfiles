import QtQuick
import Quickshell.Services.UPower
import "../"
import "../Components"
import "../Popups"

BarButton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool hasBattery: device !== null && device.isLaptopBattery
    readonly property bool isCharging: hasBattery && device.state === UPowerDeviceState.Charging
    readonly property bool isFull: hasBattery && device.state === UPowerDeviceState.FullyCharged
    readonly property int pct: hasBattery ? Math.round(device.percentage * 100) : 0

    visible: hasBattery

    iconColor: {
        if (pct <= 20)
            return Colors.active;
        return Colors.foreground;
    }

    icon: {
        if (isCharging)
            return "battery_charging_full";
        if (isFull || pct >= 95)
            return "battery_full";
        if (pct >= 80)
            return "battery_6_bar";
        if (pct >= 65)
            return "battery_5_bar";
        if (pct >= 50)
            return "battery_4_bar";
        if (pct >= 35)
            return "battery_3_bar";
        if (pct >= 20)
            return "battery_2_bar";
        if (pct >= 10)
            return "battery_1_bar";
        return "battery_0_bar";
    }

    text: pct + "%"
    active: popup.visible
    onClicked: popup.visible = !popup.visible

    BatteryPopup {
        id: popup
    }
}
