pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var players: {
        var list = Mpris.players.values || [];
        var filtered = [];
        for (var i = 0; i < list.length; i++) {
            var p = list[i];
            if (!p)
                continue;
            // Filter out playerctld proxy instance to prevent duplicate entries
            if (p.dbusName && p.dbusName.indexOf("org.mpris.MediaPlayer2.playerctld") === 0) {
                continue;
            }
            filtered.push(p);
        }
        return filtered;
    }

    readonly property bool hasPlayers: players.length > 0

    // Optional user-selected player; null means auto-pick the currently playing source
    property var pinnedPlayer: null

    readonly property var activePlayer: {
        if (pinnedPlayer && players.indexOf(pinnedPlayer) !== -1) {
            return pinnedPlayer;
        }
        for (var i = 0; i < players.length; i++) {
            if (players[i] && players[i].playbackState === MprisPlaybackState.Playing) {
                return players[i];
            }
        }
        return players.length > 0 ? players[0] : null;
    }

    function selectPlayer(player) {
        pinnedPlayer = player;
    }

    function formatTrack(player) {
        if (!player)
            return "";
        var artist = (player.trackArtist || "").trim();
        var title = (player.trackTitle || "").trim();
        if (artist !== "" && title !== "")
            return artist + " - " + title;
        if (title !== "")
            return title;
        return player.identity || "Playing";
    }
}
