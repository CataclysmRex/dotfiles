import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import "../"
import "../Services"

Rectangle {
    id: card

    required property var notificationData
    property bool compact: false

    signal closeClicked
    signal cardClicked

    readonly property bool isCritical: notificationData.urgency === NotificationUrgency.Critical

    readonly property var visibleActions: {
        try {
            var list = JSON.parse(card.notificationData.actionsJson || "[]");
            return list.filter(a => a.identifier !== "default");
        } catch (e) {
            return [];
        }
    }

    implicitHeight: contentCol.implicitHeight + 24
    radius: 10
    color: Colors.sectionBackground
    clip: true

    Rectangle {
        visible: card.isCritical
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 3
        color: Colors.accent
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: card.cardClicked()
    }

    ColumnLayout {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        anchors.leftMargin: card.isCritical ? 15 : 12
        spacing: 6

        // 1. HEADER ROW
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            IconImage {
                visible: card.notificationData.appIcon !== ""
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: Quickshell.iconPath(card.notificationData.appIcon, true)
            }

            Text {
                Layout.fillWidth: true
                text: {
                    if (card.notificationData.appName && card.notificationData.appName !== "Application") {
                        return card.notificationData.appName;
                    }
                    var icon = card.notificationData.appIcon || "";
                    if (icon !== "") {
                        var base = icon.split("/").pop().replace(/\.[^/.]+$/, "");
                        if (base.indexOf(".") !== -1) {
                            base = base.split(".").pop();
                        }
                        return base.charAt(0).toUpperCase() + base.slice(1);
                    }
                    return "Notification";
                }
                color: Colors.foreground
                opacity: 0.65
                font.pixelSize: 11
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.preferredWidth: 22
                Layout.preferredHeight: 22
                radius: 6
                color: closeMouse.containsMouse ? Colors.accent : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "close"
                    color: closeMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                    opacity: closeMouse.containsMouse ? 1.0 : 0.6
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 15
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        mouse.accepted = true;
                        card.closeClicked();
                    }
                }
            }
        }

        // 2. SUMMARY & BODY
        Text {
            visible: text !== ""
            Layout.fillWidth: true
            text: card.notificationData.summary || ""
            color: Colors.foreground
            font.pixelSize: 13
            font.weight: Font.Bold
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }

        Text {
            visible: text !== ""
            Layout.fillWidth: true
            text: card.notificationData.body || ""
            color: Colors.foreground
            opacity: 0.82
            font.pixelSize: 12
            textFormat: Text.StyledText
            wrapMode: Text.WordWrap
            maximumLineCount: card.compact ? 3 : 6
            elide: Text.ElideRight
        }

        // 3. ACTION BUTTONS
        Flow {
            visible: card.visibleActions.length > 0
            Layout.fillWidth: true
            Layout.topMargin: 4
            spacing: 6

            Repeater {
                model: card.visibleActions

                delegate: Rectangle {
                    required property var modelData

                    height: 26
                    width: actionLabel.implicitWidth + 18
                    radius: 6
                    color: actionMouse.containsMouse ? Colors.accent : Qt.rgba(Colors.foreground.r, Colors.foreground.g, Colors.foreground.b, 0.08)

                    Text {
                        id: actionLabel
                        anchors.centerIn: parent
                        text: modelData.label || "Open"
                        color: actionMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                        font.pixelSize: 11
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            mouse.accepted = true;
                            NotificationService.invokeAction(card.notificationData.notifId, modelData.identifier);
                            card.closeClicked();
                        }
                    }
                }
            }
        }
    }
}
