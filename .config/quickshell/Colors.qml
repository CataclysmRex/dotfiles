// Colors.qml
pragma Singleton
import Quickshell
import QtQuick

QtObject {
    readonly property color background: "transparent"
    readonly property color sectionBackground: "#cc242424"
    readonly property color popupBackground: "#cc333333"
    readonly property color foreground: "#cccccc"
    readonly property color active: "#888888"
    readonly property color inactive: "#333333"
    readonly property color accent: "#E97B88"
    readonly property color workspaceBorder: "#999999"
    readonly property color popupBorder: "#666666"
    readonly property color hoverBackground: Qt.rgba(Colors.foreground.r, Colors.foreground.g, Colors.foreground.b, 0.1) // Qt.alpha(foreground, 0.1)
    readonly property color subtleBackground: Qt.alpha(foreground, 0.08)
}
