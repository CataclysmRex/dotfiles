import QtQuick
import "../Components"
import "../Popups"

BarButton {
    id: root

    icon: "power_settings_new"
    active: popup.visible
    radius: root.height / 2
    onClicked: popup.visible = !popup.visible

    PowerMenu {
        id: popup
    }
}
