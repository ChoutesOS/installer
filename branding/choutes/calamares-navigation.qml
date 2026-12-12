/*
    ChoutesOS Setup: the bar at the bottom. Left: "Tools" (web browser while online, GParted before the
    installation, terminal; opened by the live session through /run/choutes-installer.conf). Right: Cancel,
    Back and the purple Next / Install button. While ChoutesOS installs and on the last page the bar is empty
    (the last page has its own Restart now button).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0

import QtQuick 2.15
import QtCore
import org.kde.plasma.networkmanagement as PlasmaNM

Rectangle {
    id: bar
    implicitHeight: 76
    height: 76
    color: "#0B0B10"

    readonly property int current: ViewManager.currentStepIndex
    readonly property bool atEnd: stepCounter.count > 0 && current === stepCounter.count - 1
    readonly property string currentName: current >= 0 && current < stepCounter.count && stepCounter.itemAt(current)
                                          ? stepCounter.itemAt(current).name : ""
    readonly property bool installing: !ViewManager.backAndNextVisible && !atEnd

    // The Network page keeps Next disabled while "Online" is chosen and there is no connection yet. The page
    // runs in another QML engine: the state is shared through a settings file.
    property bool networkPending: false
    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }
    Timer {
        interval: 300
        repeat: true
        running: bar.currentName === "Network"
        onTriggered: { shared.sync(); bar.networkPending = String(shared.value("networkPending", false)) === "true"; }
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

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 1
        color: "#1A1A24"
        visible: !bar.installing && !bar.atEnd
    }

    component SetupButton: Rectangle {
        id: button
        property string label
        property bool primary: false
        property bool ghost: false
        signal activated()
        implicitWidth: Math.max(100, text.implicitWidth + 40)
        implicitHeight: 40
        width: implicitWidth
        height: implicitHeight
        radius: 10
        opacity: enabled ? 1.0 : 0.4
        color: primary ? (area.pressed ? "#6D28D9" : (area.containsMouse ? "#9D74F8" : "#8B5CF6"))
                       : ghost ? (area.containsMouse ? "#17171F" : "transparent")
                       : (area.pressed ? "#2A2A35" : (area.containsMouse ? "#20202B" : "#17171F"))
        border.width: primary || ghost ? 0 : 1
        border.color: "#2A2A36"
        Behavior on color { ColorAnimation { duration: 100 } }
        Text {
            id: text
            anchors.centerIn: parent
            text: bar.plain(button.label)
            color: button.ghost ? "#A2A2B3" : "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 14
            font.weight: button.primary ? Font.DemiBold : Font.Medium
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

    // Tools of the installation medium: a labelled button and a small menu above it.
    Rectangle {
        id: toolsButton
        anchors.left: parent.left
        anchors.leftMargin: 40
        anchors.verticalCenter: parent.verticalCenter
        visible: !bar.installing && !bar.atEnd
        width: toolsRow.implicitWidth + 28
        height: 40
        radius: 10
        color: toolsArea.containsMouse || tools.open ? "#17171F" : "transparent"
        border.width: 1
        border.color: tools.open ? "#8B5CF6" : "#22222D"
        Row {
            id: toolsRow
            anchors.centerIn: parent
            spacing: 8
            Glyph { anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; kind: "tools"; tint: "#A2A2B3" }
            Text { anchors.verticalCenter: parent.verticalCenter; text: qsTr("Tools"); color: "#C9C9D6"; font.family: "Inter"; font.pixelSize: 13; font.weight: Font.Medium }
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
        visible: open && toolsButton.visible
        anchors.left: toolsButton.left
        anchors.bottom: toolsButton.top
        anchors.bottomMargin: 8
        width: 250
        height: toolList.implicitHeight + 12
        radius: 12
        color: "#1C1C26"
        border.width: 1
        border.color: "#2A2A36"
        Column {
            id: toolList
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 6
            Repeater {
                model: [
                    { "tool": "browser", "label": qsTr("Web browser"), "glyph": "globe", "ok": bar.online },
                    { "tool": "gparted", "label": qsTr("Partition editor (GParted)"), "glyph": "disk", "ok": bar.beforeInstall },
                    { "tool": "terminal", "label": qsTr("Terminal"), "glyph": "checklist", "ok": true }
                ]
                Rectangle {
                    width: toolList.width
                    height: 38
                    radius: 8
                    opacity: modelData.ok ? 1 : 0.4
                    color: rowArea.containsMouse && modelData.ok ? "#2A2A36" : "transparent"
                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Glyph { width: 16; height: 16; kind: modelData.glyph; tint: "#B79CFF"; anchors.verticalCenter: parent.verticalCenter }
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
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bar.launch(modelData.tool)
                    }
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 40
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        SetupButton {
            label: ViewManager.quitLabel
            ghost: true
            enabled: ViewManager.quitEnabled
            visible: ViewManager.quitVisible && !bar.atEnd && !bar.installing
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
