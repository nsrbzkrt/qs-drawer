import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

Scope {
    id: root

    property bool expanded: false
    property var allApps: []

    ListModel {
        id: filteredModel
    }

    function nameColor(str) {
        let h = 0
        for (let i = 0; i < str.length; i++) {
            h = (h * 31 + str.charCodeAt(i)) | 0
        }
        let hue = Math.abs(h) % 360
        return Qt.hsla(hue / 360, 0.35, 0.28, 1)
    }

    Process {
        id: appProc
        running: true
        command: ["python3", "-c", `
import os, configparser, json, re, sys
apps = []
dirs = [
    '/usr/share/applications',
    os.path.expanduser('~/.local/share/applications'),
    os.path.expanduser('~/.local/share/flatpak/exports/share/applications'),
    '/var/lib/flatpak/exports/share/applications'
]
seen = set()
for d in dirs:
    if os.path.exists(d):
        for root_path, _, files in os.walk(d):
            for f in files:
                if not f.endswith('.desktop'):
                    continue
                path = os.path.join(root_path, f)
                config = configparser.ConfigParser(strict=False, interpolation=None)
                try:
                    config.read(path, encoding='utf-8')
                    if 'Desktop Entry' not in config:
                        continue
                    entry = config['Desktop Entry']
                    if entry.get('NoDisplay', 'false').lower() == 'true':
                        continue
                    if entry.get('Type', 'Application') != 'Application':
                        continue
                    name = entry.get('Name', f[:-8])
                    exec_raw = entry.get('Exec', '')
                    exec_cmd = re.sub(r'%[fFuUdDnNickvm]', '', exec_raw).strip()
                    exec_cmd = ' '.join(exec_cmd.split())
                    icon = entry.get('Icon', '')
                    if name and exec_cmd and name not in seen:
                        seen.add(name)
                        apps.append({'name': name, 'exec': exec_cmd, 'icon': icon})
                except Exception as e:
                    print(f"Error on {f}: {e}", file=sys.stderr)
apps.sort(key=lambda a: a['name'].lower())
print(json.dumps(apps))
        `]

        stdout: SplitParser {
            onRead: data => {
                try {
                    root.allApps = JSON.parse(data)
                    root.refreshModel()
                } catch(e) {
                    console.warn("[appProc] JSON parse error:", e)
                }
            }
        }

        stderr: SplitParser {
            onRead: data => console.log("[appProc err]", data)
        }
    }

    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: {
            if (!appProc.running) appProc.running = true
        }
    }

    function refreshModel() {
        let query = (searchInput ? searchInput.text : "").toLowerCase()
        filteredModel.clear()
        for (let i = 0; i < allApps.length; i++) {
            let item = allApps[i]
            if (!query
                || item.name.toLowerCase().indexOf(query) !== -1
                || (item.exec && item.exec.toLowerCase().indexOf(query) !== -1)) {
                filteredModel.append(item)
            }
        }
    }

    function launch(cmd) {
        if (!cmd) return
        Quickshell.execDetached(["sh", "-c", cmd])
        root.expanded = false
        if (searchInput) searchInput.text = ""
    }

    PanelWindow {
        id: indicatorWindow

        anchors.bottom: true
        anchors.left: true
        anchors.right: true

        implicitHeight: expanded ? 450 : 15
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: root.expanded ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Item {
            anchors.fill: parent

            Rectangle {
                id: cubuk

                width: root.expanded ? 620 : 200
                height: root.expanded ? 430 : 7

                anchors.bottom: parent.bottom
                anchors.bottomMargin: 7
                anchors.horizontalCenter: parent.horizontalCenter

                color: root.expanded ? "#000000" : Qt.rgba(1, 1, 1, 0.3)
                radius: root.expanded ? 32 : 15
                clip: true
                transformOrigin: Item.Center

                Behavior on width { NumberAnimation { duration: 350; easing.type: Easing.OutBack } }
                Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.Out } }
                Behavior on radius { NumberAnimation { duration: 100; easing.type: Easing.OutQuint } }
                Behavior on color { ColorAnimation { duration: 50; easing.type: Easing.Linear } }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: !root.expanded
                    onEntered: { if (!root.expanded) root.expanded = true }
                    onClicked: { if (!root.expanded) root.expanded = true }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: root.expanded
                    acceptedButtons: Qt.RightButton
                    onClicked: {
                        root.expanded = false
                        searchInput.text = ""
                    }
                }

                Item {
                    anchors.fill: parent
                    anchors.margins: 16
                    opacity: root.expanded ? 1 : 0
                    scale: root.expanded ? 1 : 0.97
                    visible: opacity > 0
                    transformOrigin: Item.Center

                    Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutQuad } }
                    Behavior on scale { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 10

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 50
                            color: "#0c0c0c"
                            radius: 23

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 20
                                anchors.rightMargin: 10
                                spacing: 8

                                TextInput {
                                    id: searchInput
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: "#ffffff"
                                    font.pixelSize: 13
                                    focus: root.expanded
                                    selectByMouse: true
                                    activeFocusOnTab: true

                                    onTextChanged: root.refreshModel()

                                    Keys.onPressed: (event) => {
                                        if (event.key === Qt.Key_Escape) {
                                            if (searchInput.text.length > 0) {
                                                searchInput.text = ""
                                            } else {
                                                root.expanded = false
                                            }
                                            event.accepted = true
                                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                            if (appGrid.currentIndex >= 0 && appGrid.currentIndex < filteredModel.count) {
                                                root.launch(filteredModel.get(appGrid.currentIndex).exec)
                                            }
                                            event.accepted = true
                                        } else if (event.key === Qt.Key_Tab) {
                                            if (appGrid.currentIndex >= 0 && appGrid.currentIndex < filteredModel.count) {
                                                searchInput.text = filteredModel.get(appGrid.currentIndex).name
                                                searchInput.cursorPosition = searchInput.text.length
                                            }
                                            event.accepted = true
                                        } else if (event.key === Qt.Key_Down) {
                                            appGrid.moveCurrentIndexDown()
                                            event.accepted = true
                                        } else if (event.key === Qt.Key_Up) {
                                            appGrid.moveCurrentIndexUp()
                                            event.accepted = true
                                        } else if (event.key === Qt.Key_Left) {
                                            appGrid.moveCurrentIndexLeft()
                                            event.accepted = true
                                        } else if (event.key === Qt.Key_Right) {
                                            appGrid.moveCurrentIndexRight()
                                            event.accepted = true
                                        }
                                    }

                                    Text {
                                        text: "Search apps..."
                                        color: "#555555"
                                        font.pixelSize: 13
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: parent.text.length === 0
                                    }
                                }

                                Rectangle {
                                    width: 28
                                    height: 28
                                    color: closeMouse.containsMouse ? "#222222" : "#161616"
                                    radius: 14

                                    Behavior on color { ColorAnimation { duration: 100 } }

                                    Text {
                                        text: "×"
                                        color: "#888888"
                                        font.pixelSize: 15
                                        anchors.centerIn: parent
                                    }

                                    MouseArea {
                                        id: closeMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: {
                                            if (searchInput.text.length > 0) {
                                                searchInput.text = ""
                                            } else {
                                                root.expanded = false
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            color: "#0c0c0c"
                            radius: 24

                            Text {
                                anchors.centerIn: parent
                                text: searchInput.text.length > 0
                                    ? "No results for '" + searchInput.text + "'"
                                    : "No applications found"
                                color: "#555555"
                                font.pixelSize: 13
                                visible: filteredModel.count === 0
                            }

                            GridView {
                                id: appGrid
                                anchors.fill: parent
                                anchors.margins: 10
                                cellWidth: width / 6
                                cellHeight: 105
                                clip: true
                                model: filteredModel
                                onCountChanged: if (currentIndex >= count) currentIndex = 0

                                delegate: Item {
                                    width: appGrid.cellWidth
                                    height: appGrid.cellHeight

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Rectangle {
                                            id: iconBox
                                            Layout.alignment: Qt.AlignHCenter
                                            width: 78
                                            height: 72
                                            color: index === appGrid.currentIndex ? "#252525" : "#161616"
                                            radius: 20
                                            transformOrigin: Item.Center

                                            Behavior on color { ColorAnimation { duration: 120 } }

                                            Image {
                                                id: appIcon
                                                anchors.centerIn: parent
                                                width: 36
                                                height: 36
                                                source: {
                                                    if (!model.icon) return ""
                                                    if (model.icon.indexOf("/") === 0) return "file://" + model.icon
                                                    return "image://icon/" + model.icon
                                                }
                                                sourceSize.width: 36
                                                sourceSize.height: 36
                                                fillMode: Image.PreserveAspectFit
                                                visible: status === Image.Ready
                                            }

                                            Text {
                                                anchors.centerIn: parent
                                                text: (model.name || "?").charAt(0).toUpperCase()
                                                color: root.nameColor(model.name || "?")
                                                font.pixelSize: 22
                                                font.bold: true
                                                visible: appIcon.status !== Image.Ready
                                            }

                                            MouseArea {
                                                id: iconMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                onClicked: root.launch(model.exec)
                                            }
                                        }

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            Layout.preferredWidth: appGrid.cellWidth - 4
                                            text: model.name ?? ""
                                            color: index === appGrid.currentIndex ? "#cfcfcf" : "#888888"
                                            font.pixelSize: 11
                                            horizontalAlignment: Text.AlignHCenter
                                            elide: Text.ElideRight

                                            Behavior on color { ColorAnimation { duration: 120 } }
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

    onExpandedChanged: {
        if (expanded) {
            if (!appProc.running) appProc.running = true
            Qt.callLater(() => searchInput.forceActiveFocus())
        }
    }
}
