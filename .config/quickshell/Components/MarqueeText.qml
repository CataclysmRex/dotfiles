import QtQuick
import "../"

Item {
    id: root

    property string text: ""
    property color color: Colors.foreground
    property int fontWeight: Font.Medium
    property real maxWidth: 200
    property bool running: true

    readonly property bool isOverflowing: primaryText.implicitWidth > maxWidth
    readonly property real overflowDistance: Math.max(0, primaryText.implicitWidth - maxWidth)

    implicitWidth: Math.min(primaryText.implicitWidth, maxWidth)
    implicitHeight: primaryText.implicitHeight
    clip: true

    Text {
        id: primaryText
        x: 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        color: root.color
        font.weight: root.fontWeight

        // Smooth ping-pong marquee with pauses at both ends when text overflows
        SequentialAnimation on x {
            running: root.running && root.isOverflowing
            loops: Animation.Infinite

            PauseAnimation {
                duration: 1500
            }
            NumberAnimation {
                to: -root.overflowDistance
                duration: Math.max(1500, root.overflowDistance * 35)
                easing.type: Easing.InOutSine
            }
            PauseAnimation {
                duration: 1500
            }
            NumberAnimation {
                to: 0
                duration: Math.max(1500, root.overflowDistance * 35)
                easing.type: Easing.InOutSine
            }
        }

        // Reset scroll position immediately if track changes or stops overflowing
        onTextChanged: x = 0
    }
}
