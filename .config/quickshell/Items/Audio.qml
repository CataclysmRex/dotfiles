import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../"
import "../Components"
import "../Popups"

BarButton {
    id: root

    property var sink: Pipewire.defaultAudioSink
    property bool ready: sink && sink.ready
    property real volume: ready ? sink.audio.volume : 0
    property bool muted: ready ? sink.audio.muted : false

    iconColor: muted ? Colors.active : Colors.foreground
    icon: {
        if (!ready)
            return "volume_off";
        if (muted)
            return "volume_off";
        if (volume > 1)
            return "sound_detection_loud_sound";
        if (volume > 0.66)
            return "volume_up";
        if (volume > 0.33)
            return "volume_down";
        if (volume > 0)
            return "volume_mute";
        return "volume_off";
    }

    text: ready ? (volume * 100).toFixed(0) + "%" : "--"
    active: popup.visible
    onClicked: popup.visible = !popup.visible

    PwObjectTracker {
        objects: [root.sink]
    }

    Mixer {
        id: popup
    }
}
