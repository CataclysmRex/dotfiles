import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: root

    // Optional: set to your static wallpaper URI, e.g. "file:///home/user/Pictures/wall.png"
    property string wallpaperPath: ""

    LockContext {
        id: lockContext
        // Do NOT imperatively assign sessionLock.locked = false here—
        // doing so breaks the reactive binding below.
    }

    WlSessionLock {
        id: sessionLock
        locked: lockContext.locked

        WlSessionLockSurface {
            LockSurface {
                anchors.fill: parent
                context: lockContext
                wallpaperPath: root.wallpaperPath
            }
        }
    }

    function lock() {
        lockContext.reset();
        lockContext.locked = true;
    }

    // Bind in hyprland.conf:
    // bind = SUPER, L, global, quickshell:lock
    GlobalShortcut {
        name: "lock"
        description: "Lock Session"
        onPressed: root.lock()
    }
}
