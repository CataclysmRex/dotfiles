import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import "../"

PanelWindow {
    id: root

    // Target whichever monitor currently has focus in Hyprland
    screen: {
        var focused = Hyprland.focusedMonitor;
        if (focused) {
            var screens = Quickshell.screens;
            for (var i = 0; i < screens.length; i++) {
                if (screens[i].name === focused.name) {
                    return screens[i];
                }
            }
        }
        return Quickshell.screens[0];
    }

    visible: false
    color: "transparent"

    implicitWidth: 480
    implicitHeight: 540

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-launcher"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property string searchText: ""
    property int selectedIndex: 0
    property var freqMap: ({})
    property var scannedApps: []
    property var _scanBuffer: []

    readonly property string freqFilePath: Quickshell.statePath("launcher-freq.json")

    // ==========================================
    // 1. LIVE .DESKTOP RESCAN (Fixes NixOS symlink updates)
    // ==========================================
    Process {
        id: rescanProc
        command: ["sh", "-c", "python3 -c '
import os, json, configparser

dirs = []
xdg_home = os.environ.get(\"XDG_DATA_HOME\", os.path.expanduser(\"~/.local/share\"))
dirs.append(os.path.join(xdg_home, \"applications\"))
for d in os.environ.get(\"XDG_DATA_DIRS\", \"/usr/local/share:/usr/share\").split(\":\"):
    if d:
        dirs.append(os.path.join(d, \"applications\"))
# Ensure Nix profile & system paths are always checked
for extra in [\"/run/current-system/sw/share/applications\", os.path.expanduser(\"~/.nix-profile/share/applications\")]:
    if extra not in dirs:
        dirs.append(extra)

seen = {}
for base in dirs:
    if not os.path.isdir(base):
        continue
    for entry in os.listdir(base):
        if not entry.endswith(\".desktop\"):
            continue
        if entry in seen:
            continue
        path = os.path.join(base, entry)
        cp = configparser.ConfigParser(interpolation=None)
        try:
            cp.read(path, encoding=\"utf-8\")
            if not cp.has_section(\"Desktop Entry\"):
                continue
            sec = cp[\"Desktop Entry\"]
            if sec.get(\"Type\", \"\") != \"Application\":
                continue
            if sec.get(\"NoDisplay\", \"false\").lower() == \"true\" or sec.get(\"Hidden\", \"false\").lower() == \"true\":
                continue
            name = sec.get(\"Name\", \"\").strip()
            exec_cmd = sec.get(\"Exec\", \"\").strip()
            if not name or not exec_cmd:
                continue
            seen[entry] = {
                \"id\": entry[:-8],
                \"name\": name,
                \"genericName\": sec.get(\"GenericName\", \"\").strip(),
                \"comment\": sec.get(\"Comment\", \"\").strip(),
                \"icon\": sec.get(\"Icon\", \"\").strip(),
                \"execString\": exec_cmd,
                \"noDisplay\": False
            }
        except Exception:
            continue

for item in seen.values():
    print(json.dumps(item))
'"]

        onStarted: {
            root._scanBuffer = [];
        }

        stdout: SplitParser {
            onRead: line => {
                var trimmed = line.trim();
                if (!trimmed)
                    return;
                try {
                    root._scanBuffer.push(JSON.parse(trimmed));
                } catch (e) {}
            }
        }

        onExited: exitCode => {
            if (exitCode === 0 && root._scanBuffer.length > 0) {
                root.scannedApps = root._scanBuffer;
            }
        }
    }

    Process {
        id: launchFallbackProc
        property string cmd: ""
        command: ["sh", "-c", "nohup " + cmd + " >/dev/null 2>&1 &"]
    }

    function launchEntry(app) {
        // Prefer native DesktopEntries.execute() when available
        var nativeEntries = DesktopEntries.applications.values || [];
        for (var i = 0; i < nativeEntries.length; i++) {
            var n = nativeEntries[i];
            if (n && (n.id === app.id || n.name === app.name)) {
                n.execute();
                return;
            }
        }

        // Otherwise execute freshly scanned .desktop Exec line (strip %u/%F/etc. field codes)
        if (app.execString) {
            var cleaned = app.execString.replace(/\s+%[fFuUdDnNickvm]/g, "").trim();
            launchFallbackProc.cmd = cleaned;
            launchFallbackProc.running = true;
        }
    }

    // ==========================================
    // 2. FREQUENCY TRACKING
    // ==========================================
    Process {
        id: ensureStateDirProc
        command: ["sh", "-c", "mkdir -p \"$(dirname \"$1\")\"", "--", root.freqFilePath]
        onExited: {
            freqFile.setText("{}");
        }
    }

    FileView {
        id: freqFile
        path: root.freqFilePath
        blockLoading: true

        onLoaded: {
            try {
                var raw = freqFile.text();
                root.freqMap = raw ? JSON.parse(raw) : {};
            } catch (e) {
                root.freqMap = {};
            }
        }

        onLoadFailed: error => {
            root.freqMap = {};
            if (error === FileViewError.FileNotFound) {
                ensureStateDirProc.running = true;
            }
        }
    }

    function recordLaunch(app) {
        var key = app.id || app.name;
        if (!key)
            return;

        var updated = Object.assign({}, root.freqMap);
        updated[key] = (updated[key] || 0) + 1;
        root.freqMap = updated;
        freqFile.setText(JSON.stringify(updated, null, 2));
    }

    function resetSelectedCount() {
        if (filteredApps.length > 0 && selectedIndex >= 0 && selectedIndex < filteredApps.length) {
            var app = filteredApps[selectedIndex];
            var key = app.id || app.name;
            if (!key || !(key in root.freqMap))
                return;

            var updated = Object.assign({}, root.freqMap);
            delete updated[key];
            root.freqMap = updated;
            freqFile.setText(JSON.stringify(updated, null, 2));

            if (root.selectedIndex >= root.filteredApps.length) {
                root.selectedIndex = Math.max(0, root.filteredApps.length - 1);
            }
            appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
        }
    }

    // ==========================================
    // 3. FILTERING & SORTING
    // ==========================================
    readonly property var filteredApps: {
        // Use freshly scanned apps if populated, otherwise fall back to DesktopEntries
        var entries = root.scannedApps.length > 0 ? root.scannedApps : (DesktopEntries.applications.values || []);
        var query = root.searchText.trim().toLowerCase();
        var results = [];

        for (var i = 0; i < entries.length; i++) {
            var app = entries[i];
            if (!app || app.noDisplay)
                continue;

            if (query === "") {
                results.push(app);
            } else {
                var nameMatch = (app.name || "").toLowerCase().indexOf(query) !== -1;
                var genericMatch = (app.genericName || "").toLowerCase().indexOf(query) !== -1;
                var commentMatch = (app.comment || "").toLowerCase().indexOf(query) !== -1;
                if (nameMatch || genericMatch || commentMatch) {
                    results.push(app);
                }
            }
        }

        results.sort(function (a, b) {
            if (query !== "") {
                var aStarts = (a.name || "").toLowerCase().indexOf(query) === 0;
                var bStarts = (b.name || "").toLowerCase().indexOf(query) === 0;
                if (aStarts !== bStarts)
                    return aStarts ? -1 : 1;
            }

            var aCount = root.freqMap[a.id || a.name] || 0;
            var bCount = root.freqMap[b.id || b.name] || 0;
            if (aCount !== bCount) {
                return bCount - aCount;
            }

            return (a.name || "").localeCompare(b.name || "");
        });

        return results;
    }

    onSearchTextChanged: {
        selectedIndex = 0;
        appListView.positionViewAtBeginning();
    }

    onVisibleChanged: {
        if (visible) {
            searchInput.text = "";
            root.searchText = "";
            root.selectedIndex = 0;
            appListView.positionViewAtBeginning();
            searchInput.forceActiveFocus();
            // Trigger fresh .desktop scan every time the launcher opens
            rescanProc.running = false;
            rescanProc.running = true;
        }
    }

    function selectNext() {
        if (root.filteredApps.length > 0) {
            root.selectedIndex = (root.selectedIndex + 1) % root.filteredApps.length;
            appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
        }
    }

    function selectPrevious() {
        if (root.filteredApps.length > 0) {
            root.selectedIndex = (root.selectedIndex - 1 + root.filteredApps.length) % root.filteredApps.length;
            appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
        }
    }

    function launchSelected() {
        if (filteredApps.length > 0 && selectedIndex >= 0 && selectedIndex < filteredApps.length) {
            var app = filteredApps[selectedIndex];
            recordLaunch(app);
            launchEntry(app);
            root.visible = false;
        }
    }

    // Main Borderless Surface
    Rectangle {
        anchors.fill: parent
        radius: 12
        color: Colors.sectionBackground
        border.color: Colors.popupBorder

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            // ==========================================
            // 4. SEARCH BAR
            // ==========================================
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.topMargin: 4
                spacing: 10

                Text {
                    text: "search"
                    color: Colors.foreground
                    opacity: 0.6
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 20
                }

                TextInput {
                    id: searchInput
                    Layout.fillWidth: true
                    color: Colors.foreground
                    font.pixelSize: 15
                    clip: true
                    selectByMouse: true

                    onTextChanged: root.searchText = text

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Search..."
                        color: Colors.foreground
                        opacity: 0.45
                        font.pixelSize: 15
                        visible: !searchInput.text
                    }

                    Keys.onUpPressed: event => {
                        root.selectPrevious();
                        event.accepted = true;
                    }

                    Keys.onDownPressed: event => {
                        root.selectNext();
                        event.accepted = true;
                    }

                    Keys.onTabPressed: event => {
                        root.selectNext();
                        event.accepted = true;
                    }

                    Keys.onBacktabPressed: event => {
                        root.selectPrevious();
                        event.accepted = true;
                    }

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier)) {
                            root.resetSelectedCount();
                            event.accepted = true;
                        }
                    }

                    Keys.onReturnPressed: root.launchSelected()
                    Keys.onEnterPressed: root.launchSelected()
                    Keys.onEscapePressed: root.visible = false
                }
            }

            // ==========================================
            // 5. APPLICATIONS LIST
            // ==========================================
            ListView {
                id: appListView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 4
                model: root.filteredApps
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: appRow
                    required property var modelData
                    required property int index

                    readonly property bool isSelected: index === root.selectedIndex

                    width: appListView.width
                    height: 42
                    radius: 8
                    color: isSelected ? Colors.accent : "transparent"

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.selectedIndex = appRow.index
                        onClicked: {
                            root.selectedIndex = appRow.index;
                            root.launchSelected();
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 12
                        spacing: 12

                        // Application Icon
                        IconImage {
                            Layout.preferredWidth: 24
                            Layout.preferredHeight: 24
                            source: Quickshell.iconPath(appRow.modelData.icon, true)
                        }

                        // Launch glyph
                        Text {
                            text: "open_in_new"
                            color: appRow.isSelected ? Colors.sectionBackground : Colors.foreground
                            opacity: appRow.isSelected ? 0.9 : 0.65
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 16
                        }

                        // App Name + Italic Generic Description
                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            font.pixelSize: 14
                            color: appRow.isSelected ? Colors.sectionBackground : Colors.foreground
                            textFormat: Text.StyledText

                            text: {
                                var name = appRow.modelData.name || "";
                                var generic = appRow.modelData.genericName || "";
                                if (generic !== "" && generic.toLowerCase() !== name.toLowerCase()) {
                                    return name + " <i>(" + generic + ")</i>";
                                }
                                return name;
                            }
                        }
                    }
                }
            }
        }
    }

    // Hyprland GlobalShortcut trigger
    GlobalShortcut {
        name: "launcher"
        description: "Toggle Application Launcher"
        onPressed: root.visible = !root.visible
    }
}
