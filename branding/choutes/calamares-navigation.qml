/*
    ChoutesOS Setup: the bottom bar (pack 321, in the ChoutesOS 27 design). Left: a round button
    with the tools of the installation medium (web browser while online, GParted before the installation,
    terminal; they are opened by the live session, choutes-installer-session). Right: Cancel, Back and the
    purple Next / Install button. The last page has its own Restart now button, so the bar is empty there.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0

import QtQuick 2.15
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM

Rectangle {
    id: bar
    implicitHeight: 72
    height: 72
    color: "#08080C"

    readonly property int current: ViewManager.currentStepIndex
    readonly property bool atEnd: stepCounter.count > 0 && current === stepCounter.count - 1
    readonly property string currentName: current >= 0 && current < stepCounter.count && stepCounter.itemAt(current)
                                          ? stepCounter.itemAt(current).name : ""

    // The Network page asks for a connection when "Connect to the internet" is chosen; until there is
    // one, Next stays disabled there. The page runs in another QML engine: the state is shared through a
    // settings file.
    property bool networkPending: false
    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }
    Timer {
        interval: 300
        repeat: true
        running: bar.currentName === "Network"
        onTriggered: bar.networkPending = String(shared.value("networkPending", false)) === "true"
    }

    PlasmaNM.NetworkStatus { id: networkStatus }
    readonly property bool online: networkStatus.connectivity == 4
    readonly property bool beforeInstall: ViewManager.backAndNextVisible && !bar.atEnd
    property int launches: 0
    function launch(tool) {
        bar.launches++;
        shared.setValue("launch", tool + "-" + Date.now() + "-" + bar.launches);
        shared.sync();
        tools.open = false;
    }
    function plain(text) {
        return String(text).replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&")
    }

    Repeater {
        id: stepCounter
        model: ViewManager
        delegate: Item { property string name: display }
    }

    component SetupButton: Rectangle {
        id: button
        property string label
        property bool primary: false
        signal activated()
        implicitWidth: Math.max(88, text.implicitWidth + 36)
        implicitHeight: 34
        width: implicitWidth
        height: implicitHeight
        radius: 4
        opacity: enabled ? 1.0 : 0.45
        color: primary ? (area.pressed ? "#6D28D9" : (area.containsMouse ? "#8B5CF6" : "#7C3AED"))
                       : (area.pressed ? "#33333F" : (area.containsMouse ? "#2A2A35" : "#1C1C26"))
        Behavior on color { ColorAnimation { duration: 90 } }
        Text {
            id: text
            anchors.centerIn: parent
            text: bar.plain(button.label)
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: button.primary ? Font.DemiBold : Font.Normal
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: button.enabled
            cursorShape: Qt.PointingHandCursor
            onClicked: button.activated()
        }
    }

    // Tools of the installation medium: a round button and a small menu above it.
    Rectangle {
        id: toolsButton
        anchors.left: parent.left
        anchors.leftMargin: 48
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        height: 30
        radius: 15
        visible: !bar.atEnd
        color: toolsArea.containsMouse || tools.open ? "#1C1C26" : "transparent"
        border.width: 1.5
        border.color: "#8A8AA0"
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 16
            height: 16
            source: "applications-utilities"
            color: "#D8D5E2"
            isMask: true
        }
        MouseArea {
            id: toolsArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tools.open = !tools.open
        }
    }

    Rectangle {
        id: tools
        property bool open: false
        visible: open && !bar.atEnd
        anchors.left: toolsButton.left
        anchors.bottom: toolsButton.top
        anchors.bottomMargin: 10
        width: 220
        height: toolList.implicitHeight + 12
        radius: 8
        color: "#1E1C26"
        border.width: 1
        border.color: "#2A2A35"
        z: 10
        Column {
            id: toolList
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 6
            Repeater {
                model: [
                    { "tool": "browser", "label": qsTr("Web browser"), "icon": "internet-web-browser", "ok": bar.online },
                    { "tool": "gparted", "label": qsTr("GParted"), "icon": "gparted", "ok": bar.beforeInstall },
                    { "tool": "terminal", "label": qsTr("Terminal"), "icon": "utilities-terminal", "ok": true }
                ]
                Rectangle {
                    width: toolList.width
                    height: 34
                    radius: 4
                    opacity: modelData.ok ? 1 : 0.4
                    color: rowArea.containsMouse && modelData.ok ? "#2D2B38" : "transparent"
                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Kirigami.Icon { width: 16; height: 16; source: modelData.icon; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.label + (modelData.tool === "browser" && !bar.online ? qsTr(" (needs the internet)") : "")
                            color: "#F3F3F7"
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                    }
                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: modelData.ok
                        onClicked: bar.launch(modelData.tool)
                    }
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 48
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        SetupButton {
            label: ViewManager.quitLabel
            enabled: ViewManager.quitEnabled
            visible: ViewManager.quitVisible && !bar.atEnd
            onActivated: ViewManager.quit()
        }
        SetupButton {
            label: ViewManager.backLabel
            enabled: ViewManager.backEnabled
            visible: ViewManager.backAndNextVisible && !bar.atEnd
            onActivated: ViewManager.back()
        }
        SetupButton {
            label: ViewManager.nextLabel
            primary: true
            enabled: ViewManager.nextEnabled && !(bar.networkPending && bar.currentName === "Network")
            visible: ViewManager.backAndNextVisible && !bar.atEnd
            onActivated: ViewManager.next()
        }
    }
}
