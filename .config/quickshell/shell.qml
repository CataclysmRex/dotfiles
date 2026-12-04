//@ pragma UseQApplication
//@ pragma RespectSystemStyle

import QtQuick
import Quickshell

import "./Bar"
import "./Launcher"
import "./Services"
import "./Popups"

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

    // Ensures the NotificationService singleton instantiates immediately on startup
    Component.onCompleted: {
        void NotificationService.unreadCount;
    }
}
