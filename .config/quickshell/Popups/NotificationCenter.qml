import QtQuick
import QtQuick.Layouts
import "../"
import "../Components"
import "../Services"

BasePopup {
    id: root

    ColumnLayout {
        Layout.preferredWidth: 340
        Layout.minimumWidth: 340
        spacing: 12

        // ==========================================
        // 1. HEADER (Title + DND + Clear All)
        // ==========================================
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: "Notifications" + (NotificationService.unreadCount > 0 ? " (" + NotificationService.unreadCount + ")" : "")
                color: Colors.foreground
                font.pixelSize: 14
                font.weight: Font.Bold
            }

            // Do Not Disturb Toggle
            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 8
                color: NotificationService.dnd ? Colors.accent : (dndMouse.containsMouse ? Qt.rgba(Colors.foreground.r, Colors.foreground.g, Colors.foreground.b, 0.1) : "transparent")

                Text {
                    anchors.centerIn: parent
                    text: NotificationService.dnd ? "notifications_off" : "notifications"
                    color: NotificationService.dnd ? Colors.sectionBackground : Colors.foreground
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 18
                }

                MouseArea {
                    id: dndMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationService.dnd = !NotificationService.dnd
                }
            }

            // Clear All Button
            Rectangle {
                visible: NotificationService.unreadCount > 0
                Layout.preferredWidth: clearLabel.implicitWidth + 16
                Layout.preferredHeight: 28
                radius: 8
                color: clearMouse.containsMouse ? Colors.accent : Qt.rgba(Colors.foreground.r, Colors.foreground.g, Colors.foreground.b, 0.08)

                Text {
                    id: clearLabel
                    anchors.centerIn: parent
                    text: "Clear"
                    color: clearMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationService.clearAll()
                }
            }
        }

        // ==========================================
        // 2. NOTIFICATION LIST / EMPTY STATE
        // ==========================================
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: NotificationService.unreadCount === 0 ? 140 : Math.min(440, historyList.contentHeight)

            // Empty State
            ColumnLayout {
                visible: NotificationService.unreadCount === 0
                anchors.centerIn: parent
                spacing: 8

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: NotificationService.dnd ? "notifications_off" : "notifications_paused"
                    color: Colors.foreground
                    opacity: 0.35
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 36
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: NotificationService.dnd ? "Do Not Disturb is on" : "No notifications"
                    color: Colors.foreground
                    opacity: 0.5
                    font.pixelSize: 13
                }
            }

            // Scrollable History List
            ListView {
                id: historyList
                visible: NotificationService.unreadCount > 0
                anchors.fill: parent
                clip: true
                spacing: 8
                boundsBehavior: Flickable.StopAtBounds
                model: NotificationService.notifications

                delegate: NotificationCard {
                    required property var model

                    width: historyList.width
                    notificationData: model
                    color: Qt.rgba(Colors.foreground.r, Colors.foreground.g, Colors.foreground.b, 0.05)

                    onCloseClicked: NotificationService.removeNotification(model.notifId)

                    onCardClicked: {
                        NotificationService.invokeAction(model.notifId, "default");
                        NotificationService.removeNotification(model.notifId);
                    }
                }
            }
        }
    }
}
