import QtQuick
import QtQuick.Layouts
import Quickshell
import "../"

Item {
    id: root

    required property var context
    property string wallpaperPath: "" // Set to "file:///path/to/wallpaper.png" or leave empty for solid color

    // Sync local input box with the shared context text
    onContextChanged: {
        if (context) {
            passwordInput.text = context.currentText;
        }
    }

    Connections {
        target: root.context
        function onCurrentTextChanged() {
            if (passwordInput.text !== root.context.currentText) {
                passwordInput.text = root.context.currentText;
            }
        }
    }

    // Focus the password field when clicked anywhere on the screen
    MouseArea {
        anchors.fill: parent
        onClicked: passwordInput.forceActiveFocus()
    }

    // ==========================================
    // 1. STATIC BACKGROUND
    // ==========================================
    Rectangle {
        anchors.fill: parent
        color: Colors.sectionBackground

        Image {
            anchors.fill: parent
            source: root.wallpaperPath
            fillMode: Image.PreserveAspectCrop
            visible: root.wallpaperPath !== ""
            asynchronous: true
        }

        // Subtle dark scrim so clock & input stay readable over bright wallpapers
        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: root.wallpaperPath !== "" ? 0.45 : 0.0
        }
    }

    // ==========================================
    // 2. CENTER CLUSTER (Clock + Prompt)
    // ==========================================
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 28
        width: 320

        // Clock & Date
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Text {
                id: clockText
                Layout.alignment: Qt.AlignHCenter
                color: Colors.foreground
                font.pixelSize: 64
                font.weight: Font.Bold
                text: Qt.formatTime(new Date(), "HH:mm")
            }

            Text {
                id: dateText
                Layout.alignment: Qt.AlignHCenter
                color: Colors.foreground
                opacity: 0.75
                font.pixelSize: 16
                font.weight: Font.Medium
                text: Qt.formatDate(new Date(), "dddd, d MMMM")
            }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: {
                    var now = new Date();
                    clockText.text = Qt.formatTime(now, "HH:mm");
                    dateText.text = Qt.formatDate(now, "dddd, d MMMM");
                }
            }
        }

        // User Label
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Text {
                text: "person"
                color: Colors.accent
                font.family: "Material Symbols Rounded"
                font.pixelSize: 20
            }

            Text {
                text: Quickshell.env("USER") || "User"
                color: Colors.foreground
                font.pixelSize: 15
                font.weight: Font.Medium
            }
        }

        // Password Input Pill
        Rectangle {
            Layout.fillWidth: true
            height: 46
            radius: 12
            color: Colors.sectionBackground
            border.width: 1
            border.color: {
                if (root.context.showFailure)
                    return Colors.active;
                if (passwordInput.activeFocus)
                    return Colors.accent;
                return Colors.popupBorder;
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    text: "lock"
                    color: Colors.foreground
                    opacity: 0.55
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 18
                }

                TextInput {
                    id: passwordInput
                    Layout.fillWidth: true
                    color: Colors.foreground
                    font.pixelSize: 15
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    enabled: !root.context.unlockInProgress
                    focus: true
                    clip: true

                    onTextChanged: {
                        if (root.context.currentText !== text) {
                            root.context.currentText = text;
                        }
                        if (root.context.showFailure && text.length > 0) {
                            root.context.showFailure = false;
                        }
                    }

                    Keys.onReturnPressed: root.context.tryUnlock()
                    Keys.onEnterPressed: root.context.tryUnlock()

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: root.context.unlockInProgress ? "Checking..." : "Password"
                        color: Colors.foreground
                        opacity: 0.4
                        font.pixelSize: 15
                        visible: !passwordInput.text
                    }
                }

                // Inline Submit Button
                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: 8
                    color: submitMouse.containsMouse ? Colors.hoverBackground : "transparent"
                    visible: passwordInput.text.length > 0 || root.context.unlockInProgress

                    Text {
                        anchors.centerIn: parent
                        text: root.context.unlockInProgress ? "hourglass_empty" : "arrow_forward"
                        color: Colors.accent
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 18
                    }

                    MouseArea {
                        id: submitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.context.tryUnlock()
                    }
                }
            }
        }

        // Fixed-height feedback line so the layout never jumps on error
        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: 18
            color: Colors.active
            font.pixelSize: 13
            font.weight: Font.Medium
            text: root.context.showFailure ? root.context.failureMessage : ""
            opacity: root.context.showFailure ? 1.0 : 0.0
        }
    }
}
