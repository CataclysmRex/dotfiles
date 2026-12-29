import QtQuick
import Quickshell
import Quickshell.Services.Pam

Scope {
    id: root

    property string currentText: ""
    property bool unlockInProgress: false
    property bool showFailure: false
    property string failureMessage: ""
    property bool locked: false

    signal unlocked

    function reset() {
        currentText = "";
        showFailure = false;
        failureMessage = "";
        unlockInProgress = false;
    }

    function tryUnlock() {
        if (currentText.length === 0 || unlockInProgress)
            return;

        unlockInProgress = true;
        showFailure = false;
        failureMessage = "";
        pam.start();
    }

    PamContext {
        id: pam

        // Uses /etc/pam.d/login by default; switch to "hyprlock" or a custom file if configured
        config: "login"

        onPamMessage: {
            if (this.responseRequired) {
                this.respond(root.currentText);
            }
        }

        onCompleted: result => {
            root.unlockInProgress = false;

            if (result === PamResult.Success) {
                root.reset();
                root.locked = false;
                root.unlocked();
            } else {
                root.currentText = "";
                root.showFailure = true;
                root.failureMessage = result === PamResult.Error ? "Authentication error" : "Incorrect password";
            }
        }
    }
}
