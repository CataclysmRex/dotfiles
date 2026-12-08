pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property int current: 0
    property int max: 100
    readonly property real percentage: max > 0 ? Math.round((current / max) * 100) : 0

    // Read current and max brightness values via brightnessctl -m (machine-readable)
    Process {
        id: readProc
        command: ["brightnessctl", "-m"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                // Format: device,class,current,percentage%,max
                var parts = line.trim().split(",");
                if (parts.length >= 5) {
                    root.available = true;
                    root.current = parseInt(parts[2], 10) || 0;
                    root.max = parseInt(parts[4], 10) || 100;
                }
            }
        }
    }

    // React immediately to hardware brightness key changes without polling
    Process {
        id: udevMonitor
        command: ["udevadm", "monitor", "--subsystem-match=backlight", "--udev"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (line.indexOf("change") !== -1) {
                    readProc.running = true;
                }
            }
        }
    }

    Process {
        id: setProc
        property string targetPct: "50%"
        command: ["brightnessctl", "set", targetPct]
        onExited: readProc.running = true
    }

    function setPercentage(pct) {
        var clamped = Math.max(1, Math.min(100, Math.round(pct)));
        root.current = Math.round((clamped / 100) * root.max);
        setProc.targetPct = clamped + "%";
        setProc.running = true;
    }
}
