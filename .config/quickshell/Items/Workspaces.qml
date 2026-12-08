import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland

import "../"

Row {
    id: root
    leftPadding: 5
    rightPadding: root.leftPadding
    spacing: 5
    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: wsPill

            required property var modelData

            readonly property bool isFocused: modelData.focused === true || (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === modelData.id)
            readonly property bool isActiveOther: !isFocused && modelData.active
            readonly property bool isUrgent: modelData.urgent === true
            readonly property bool isOccupied: modelData.toplevels && modelData.toplevels.values.length > 0

            // Uniform width across all states (24px min, expanding slightly only for 2-digit numbers)
            implicitWidth: Math.max(24, wsLabel.implicitWidth + 12)
            implicitHeight: 24
            radius: 8

            color: {
                if (isUrgent)
                    return Colors.active;
                if (isFocused)
                    return Colors.accent;
                if (isActiveOther)
                    return Qt.alpha(Colors.accent, 0.22);
                if (wsMouse.containsMouse)
                    return Qt.alpha(Colors.foreground, 0.16);
                if (isOccupied)
                    return Colors.hoverBackground;
                return "transparent";
            }

            // border.width: isActiveOther && !isUrgent ? 1 : 0
            // border.color: Colors.accent

            Text {
                id: wsLabel
                anchors.centerIn: parent
                text: modelData.id
                color: {
                    if (wsPill.isUrgent || wsPill.isFocused)
                        return Colors.sectionBackground;
                    if (wsPill.isActiveOther)
                        return Colors.accent;
                    return Colors.foreground;
                }
                opacity: (wsPill.isFocused || wsPill.isActiveOther || wsPill.isUrgent || wsPill.isOccupied) ? 1.0 : 0.45
                font.weight: (wsPill.isFocused || wsPill.isUrgent) ? Font.Bold : Font.Medium
            }

            MouseArea {
                id: wsMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: modelData.activate()
            }
        }
    }
}
