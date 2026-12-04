import QtQuick
import QtQuick.Layouts
import "../"

Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property bool active: false
    property color iconColor: Colors.foreground
    property color textColor: Colors.foreground
    property int iconSize: 16
    property real horizontalPadding: text !== "" ? 8 : 0

    default property alias overlayData: overlayContainer.data

    signal clicked

    readonly property bool isIconOnly: icon !== "" && text === ""

    implicitWidth: isIconOnly ? 28 : (contentRow.implicitWidth + horizontalPadding * 2)
    implicitHeight: 28
    radius: 8

    color: root.active ? Colors.accent : (mouseArea.containsMouse ? Colors.hoverBackground : "transparent")

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 5

        Text {
            visible: root.icon !== ""
            Layout.alignment: Qt.AlignVCenter
            text: root.icon
            color: root.active ? Colors.sectionBackground : root.iconColor
            font.family: "Material Symbols Rounded"
            font.pixelSize: root.iconSize
        }

        Text {
            visible: root.text !== ""
            Layout.alignment: Qt.AlignVCenter
            text: root.text
            color: root.active ? Colors.sectionBackground : root.textColor
            font.weight: Font.Medium
        }
    }

    Item {
        id: overlayContainer
        anchors.fill: parent
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
