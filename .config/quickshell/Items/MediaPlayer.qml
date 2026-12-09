import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../"
import "../Components"
import "../Popups"
import "../Services"

RowLayout {
    id: root

    readonly property var player: MediaService.activePlayer
    readonly property bool isPlaying: player !== null && player.playbackState === MprisPlaybackState.Playing

    visible: MediaService.hasPlayers
    spacing: 2

    // 1. Clickable Track Label Button -> Opens Player Switcher Popup
    BarButton {
        id: trackBtn

        text: MediaService.formatTrack(root.player)
        marquee: true
        maxTextWidth: 200
        active: mediaPopup.visible
        onClicked: mediaPopup.visible = !mediaPopup.visible

        MediaPopup {
            id: mediaPopup
        }
    }

    // 2. Previous Button
    BarButton {
        icon: "skip_previous"
        opacity: (root.player && root.player.canGoPrevious) ? 1.0 : 0.35
        onClicked: {
            if (root.player && root.player.canGoPrevious) {
                root.player.previous();
            }
        }
    }

    // 3. Play / Pause Button
    BarButton {
        icon: root.isPlaying ? "pause" : "play_arrow"
        onClicked: {
            if (root.player) {
                root.player.togglePlaying();
            }
        }
    }

    // 4. Next Button
    BarButton {
        icon: "skip_next"
        opacity: (root.player && root.player.canGoNext) ? 1.0 : 0.35
        onClicked: {
            if (root.player && root.player.canGoNext) {
                root.player.next();
            }
        }
    }
}
