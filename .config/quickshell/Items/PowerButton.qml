import QtQuick
import "../Components"
import "../Popups"

BarButton {
    id: root

    icon: "power_settings_new"
    active: popup.visible
    onClicked: popup.visible = !popup.visible

    PowerMenu {
        id: popup
    }
}
