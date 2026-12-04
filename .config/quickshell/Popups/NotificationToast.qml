import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../"
import "../Components"
import "../Services"

Scope {
    id: root

    // Configurable behavior toggles
    property bool showOnAllMonitors: false
    property bool allowOverFullscreen: true

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: toastWindow
            required property var modelData
            screen: modelData

            readonly property bool isFocusedMonitor: {
                var focused = Hyprland.focusedMonitor;
                return focused ? (focused.name === toastWindow.screen.name) : true;
            }

            visible: NotificationService.activeToasts.count > 0 && (root.showOnAllMonitors || toastWindow.isFocusedMonitor)

            anchors {
                top: true
                right: true
            }

            margins {
                top: 48    // Clears the 34px bar + 8px top margin + 6px gap
                right: 20  // Matches BarWindow right margin
            }

            implicitWidth: 340
            implicitHeight: Math.min(toastList.contentHeight, screen.height - 68)
            color: "transparent"

            WlrLayershell.layer: root.allowOverFullscreen ? WlrLayer.Overlay : WlrLayer.Top
            WlrLayershell.namespace: "quickshell-notifications"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusiveZone: -1

            ListView {
                id: toastList
                anchors.fill: parent
                spacing: 8
                interactive: false
                model: NotificationService.activeToasts

                delegate: Item {
                    id: toastDelegate
                    required property var model

                    width: toastList.width
                    height: card.implicitHeight

                    HoverHandler {
                        id: cardHover
                    }

                    Timer {
                        id: expireTimer
                        interval: toastDelegate.model.timeoutMs
                        running: toastDelegate.model.timeoutMs > 0 && !cardHover.hovered
                        repeat: false
                        onTriggered: NotificationService.dismissToast(toastDelegate.model.notifId)
                    }

                    NotificationCard {
                        id: card
                        width: parent.width
                        notificationData: toastDelegate.model
                        compact: true
                        color: Colors.popupBackground
                        border.color: Colors.popupBorder
                        border.width: 1

                        // Clicking X removes it from both toasts and history
                        onCloseClicked: NotificationService.removeNotification(toastDelegate.model.notifId)

                        // Clicking card triggers default action and removes it
                        onCardClicked: {
                            NotificationService.invokeAction(toastDelegate.model.notifId, "default");
                            NotificationService.removeNotification(toastDelegate.model.notifId);
                        }
                    }
                }
            }
        }
    }
}
