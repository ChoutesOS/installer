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
        bar.toolsOpen = false;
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

    // Tools of the installation medium: a labelled button; the tools open beside it, inside this bar.
    // Pack 336: the menu was drawn above the button, outside this bar, where Calamares does not show it (clicking
    // Tools showed nothing). The tools are now a row of buttons in the bar itself.
    property bool toolsOpen: false
    Rectangle {
        id: toolsButton
        anchors.left: parent.left
        anchors.leftMargin: 40
        anchors.verticalCenter: parent.verticalCenter
        visible: !bar.installing && !bar.atEnd
        width: toolsRow.implicitWidth + 28
        height: 40
        radius: 10
        color: toolsArea.containsMouse || bar.toolsOpen ? "#17171F" : "transparent"
        border.width: 1
        border.color: bar.toolsOpen ? "#8B5CF6" : "#22222D"
        Row {
            id: toolsRow
            anchors.centerIn: parent
            spacing: 8
            Glyph { anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; kind: "tools"; tint: bar.toolsOpen ? "#B79CFF" : "#A2A2B3" }
            Text { anchors.verticalCenter: parent.verticalCenter; text: qsTr("Tools"); color: "#C9C9D6"; font.family: "Inter"; font.pixelSize: 13; font.weight: Font.Medium }
            Text { anchors.verticalCenter: parent.verticalCenter; text: bar.toolsOpen ? "‹" : "›"; color: "#8A8AA0"; font.family: "Inter"; font.pixelSize: 15 }
        }
        MouseArea {
            id: toolsArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: bar.toolsOpen = !bar.toolsOpen
        }
    }
    Row {
        id: toolChips
        anchors.left: toolsButton.right
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        visible: bar.toolsOpen && toolsButton.visible
        Repeater {
            model: [
                { "tool": "browser", "label": bar.online ? qsTr("Web browser") : qsTr("Web browser (needs the internet)"), "glyph": "globe", "ok": bar.online },
                { "tool": "gparted", "label": qsTr("Partition editor"), "glyph": "disk", "ok": bar.beforeInstall },
                { "tool": "terminal", "label": qsTr("Terminal"), "glyph": "checklist", "ok": true }
            ]
            Rectangle {
                height: 40
                width: chipRow.implicitWidth + 26
                radius: 10
                opacity: modelData.ok ? 1 : 0.4
                color: chipArea.containsMouse && modelData.ok ? "#2A2A36" : "#1C1C26"
                border.width: 1
                border.color: "#2A2A36"
                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 8
                    Glyph { width: 16; height: 16; kind: modelData.glyph; tint: "#B79CFF"; anchors.verticalCenter: parent.verticalCenter }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: "#F3F3F7"; font.family: "Inter"; font.pixelSize: 13 }
                }
                MouseArea {
                    id: chipArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: modelData.ok
                    cursorShape: Qt.PointingHandCursor
                    onClicked: bar.launch(modelData.tool)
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
