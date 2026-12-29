//@ pragma UseQApplication
//@ pragma RespectSystemStyle

import QtQuick
import Quickshell

import "./Bar"
import "./Launcher"
import "./Services"
import "./Popups"
import "Lock"

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: BarWindow {}
    }

    LauncherWindow {}

    NotificationToast {
        showOnAllMonitors: false
        allowOverFullscreen: true
    }

    LockWindow {
        id: lockWindow
        // Leave empty for solid Colors.sectionBackground, or pass a file:// path
        wallpaperPath: "file://" + Quickshell.env("HOME") + "/.local/share/wallpapers/wallhaven-yqg6r7.jpg"
    }

    // Ensures the NotificationService singleton instantiates immediately on startup
    Component.onCompleted: {
        void NotificationService.unreadCount;
    }
}
