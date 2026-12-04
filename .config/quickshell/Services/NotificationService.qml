pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool dnd: false
    property int minTimeout: 5000 // Minimum toast duration in milliseconds

    property ListModel notifications: ListModel {}
    property ListModel activeToasts: ListModel {}

    property var _rawMap: ({})

    readonly property int unreadCount: notifications.count

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            notification.tracked = true;

            var id = notification.id;
            root._rawMap[id] = notification;

            // Calculate effective timeout:
            // 0 = persistent (never auto-dismiss), otherwise enforce at least root.minTimeout
            var requested = notification.expireTimeout;
            var effectiveTimeout = requested === 0 ? 0 : Math.max(root.minTimeout, requested > 0 ? requested : 0);

            var actionList = [];
            var rawActions = notification.actions || [];
            for (var i = 0; i < rawActions.length; i++) {
                actionList.push({
                    identifier: rawActions[i].identifier || "",
                    label: rawActions[i].label || rawActions[i].text || ""
                });
            }

            var entry = {
                notifId: id,
                appName: notification.appName || "Application",
                appIcon: notification.appIcon || "",
                summary: notification.summary || "",
                body: notification.body || "",
                image: notification.image || "",
                urgency: notification.urgency,
                timeoutMs: effectiveTimeout,
                actionsJson: JSON.stringify(actionList)
            };

            root.notifications.insert(0, entry);

            if (!root.dnd) {
                root.activeToasts.insert(0, entry);
            }

            notification.closed.connect(() => {
                root._removeFromModels(id);
            });
        }
    }

    function invokeAction(notifId, identifier) {
        var raw = root._rawMap[notifId];
        if (!raw || !raw.actions)
            return;

        for (var i = 0; i < raw.actions.length; i++) {
            if (raw.actions[i].identifier === identifier) {
                raw.actions[i].invoke();
                break;
            }
        }
    }

    function _removeFromModels(id) {
        delete root._rawMap[id];

        for (var i = root.activeToasts.count - 1; i >= 0; i--) {
            if (root.activeToasts.get(i).notifId === id) {
                root.activeToasts.remove(i);
            }
        }
        for (var j = root.notifications.count - 1; j >= 0; j--) {
            if (root.notifications.get(j).notifId === id) {
                root.notifications.remove(j);
            }
        }
    }

    function dismissToast(id) {
        for (var i = root.activeToasts.count - 1; i >= 0; i--) {
            if (root.activeToasts.get(i).notifId === id) {
                root.activeToasts.remove(i);
            }
        }
    }

    function removeNotification(id) {
        var raw = root._rawMap[id];
        root._removeFromModels(id);
        if (raw) {
            raw.dismiss();
        }
    }

    function clearAll() {
        var raws = Object.values(root._rawMap);
        root._rawMap = ({});
        root.activeToasts.clear();
        root.notifications.clear();

        for (var i = 0; i < raws.length; i++) {
            if (raws[i]) {
                raws[i].dismiss();
            }
        }
    }
}
