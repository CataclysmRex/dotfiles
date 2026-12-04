import QtQuick
import Quickshell
import "../Components"
import "../Popups"

BarButton {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    text: Qt.formatDateTime(clock.date, "hh:mm:ss AP")
    active: popup.visible
    onClicked: popup.visible = !popup.visible

    Calendar {
        id: popup
    }
}
