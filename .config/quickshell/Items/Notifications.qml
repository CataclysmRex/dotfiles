import QtQuick
import "../"
import "../Components"
import "../Popups"
import "../Services"

BarButton {
    id: root

    icon: NotificationService.dnd ? "notifications_off" : (NotificationService.unreadCount > 0 ? "notifications_active" : "notifications")
    active: notifPopup.visible
    onClicked: notifPopup.visible = !notifPopup.visible

    // Unread indicator dot
    Rectangle {
        visible: NotificationService.unreadCount > 0 && !notifPopup.visible && !NotificationService.dnd
        width: 6
        height: 6
        radius: 3
        color: Colors.accent
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 5
        anchors.rightMargin: 5
    }

    NotificationCenter {
        id: notifPopup
    }
}
