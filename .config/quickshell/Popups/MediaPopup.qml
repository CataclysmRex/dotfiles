import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import "../"
import "../Components"
import "../Services"

BasePopup {
    id: root

    ColumnLayout {
        Layout.preferredWidth: 340
        Layout.minimumWidth: 340
        spacing: 12

        // ==========================================
        // 1. HEADER
        // ==========================================
        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: "Media Players (" + MediaService.players.length + ")"
                color: Colors.foreground
                font.pixelSize: 14
                font.weight: Font.Bold
            }

            // Reset to automatic active-player switching if pinned
            Rectangle {
                visible: MediaService.pinnedPlayer !== null
                Layout.preferredWidth: autoLabel.implicitWidth + 14
                Layout.preferredHeight: 24
                radius: 6
                color: autoMouse.containsMouse ? Colors.accent : Colors.hoverBackground

                Text {
                    id: autoLabel
                    anchors.centerIn: parent
                    text: "Auto"
                    color: autoMouse.containsMouse ? Colors.sectionBackground : Colors.foreground
                    font.pixelSize: 11
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: autoMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: MediaService.selectPlayer(null)
                }
            }
        }

        // ==========================================
        // 2. PLAYER LIST
        // ==========================================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: MediaService.players

                delegate: Rectangle {
                    id: playerCard
                    required property var modelData

                    readonly property bool isCurrent: MediaService.activePlayer === modelData
                    readonly property bool isPlaying: modelData.playbackState === MprisPlaybackState.Playing

                    Layout.fillWidth: true
                    implicitHeight: cardRow.implicitHeight + 20
                    radius: 10
                    color: isCurrent ? Qt.alpha(Colors.accent, 0.16) : Colors.hoverBackground

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: MediaService.selectPlayer(playerCard.modelData)
                    }

                    RowLayout {
                        id: cardRow
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: 10
                        spacing: 10

                        // Album Art with App Icon Fallback
                        Rectangle {
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            radius: 8
                            color: Colors.hoverBackground
                            clip: true

                            readonly property string artUrl: playerCard.modelData.trackArtUrl || ""
                            readonly property bool hasArt: artUrl !== "" && artImage.status === Image.Ready

                            Image {
                                id: artImage
                                anchors.fill: parent
                                source: parent.artUrl
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: parent.hasArt
                            }

                            IconImage {
                                visible: !parent.hasArt && (playerCard.modelData.desktopEntry || "") !== ""
                                anchors.centerIn: parent
                                width: 20
                                height: 20
                                source: Quickshell.iconPath(playerCard.modelData.desktopEntry, true)
                            }

                            Text {
                                visible: !parent.hasArt && (playerCard.modelData.desktopEntry || "") === ""
                                anchors.centerIn: parent
                                text: "music_note"
                                color: playerCard.isCurrent ? Colors.accent : Colors.foreground
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                            }
                        }

                        Text {
                            visible: (playerCard.modelData.desktopEntry || "") === ""
                            text: "music_note"
                            color: playerCard.isCurrent ? Colors.accent : Colors.foreground
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 20
                        }

                        // Player Name + Track Info
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: playerCard.modelData.identity || "Player"
                                color: playerCard.isCurrent ? Colors.accent : Colors.foreground
                                opacity: playerCard.isCurrent ? 1.0 : 0.65
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: MediaService.formatTrack(playerCard.modelData)
                                color: Colors.foreground
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }

                        // Per-player Transport Controls
                        RowLayout {
                            spacing: 2

                            BarButton {
                                icon: "skip_previous"
                                opacity: playerCard.modelData.canGoPrevious ? 1.0 : 0.35
                                onClicked: {
                                    if (playerCard.modelData.canGoPrevious) {
                                        playerCard.modelData.previous();
                                    }
                                }
                            }

                            BarButton {
                                icon: playerCard.isPlaying ? "pause" : "play_arrow"
                                onClicked: playerCard.modelData.togglePlaying()
                            }

                            BarButton {
                                icon: "skip_next"
                                opacity: playerCard.modelData.canGoNext ? 1.0 : 0.35
                                onClicked: {
                                    if (playerCard.modelData.canGoNext) {
                                        playerCard.modelData.next();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
