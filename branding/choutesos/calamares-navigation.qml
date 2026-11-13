/*
    Choutes Project installer navigation bar: step progress, Cancel, Back, and Next.
    On the last page there is only "Restart Now": the installation is complete and the
    computer starts Choutes Project from the disk.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0

import QtQuick 2.15
import QtCore
import org.kde.kirigami as Kirigami

Rectangle {
    id: bar
    height: 64
    color: "#15131F"

    readonly property int stepCount: Math.max(1, stepCounter.count)
    readonly property int current: ViewManager.currentStepIndex
    readonly property bool atEnd: stepCounter.count > 0 && current === stepCounter.count - 1
    readonly property string currentName: current >= 0 && current < stepCounter.count && stepCounter.itemAt(current)
                                          ? stepCounter.itemAt(current).name : ""

    // The Network page asks for a connection when "Connect to the internet" is chosen;
    // until there is one, Next stays disabled on that page. The page runs in another QML
    // engine, so it shares its state through a settings file (QSettings objects of one
    // process see each other's changes at once).
    property bool networkPending: false
    Settings {
        id: shared
        location: "file:///run/choutesos-installer.conf"
    }
    Timer {
        interval: 300
        repeat: true
        running: bar.currentName === "Network"
        onTriggered: bar.networkPending = String(shared.value("networkPending", false)) === "true"
    }

    // Counts the steps and keeps their names; the steps are added after the window is created.
    Repeater {
        id: stepCounter
        model: ViewManager
        delegate: Item { property string name: display }
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: "#241F35"
    }

    // Overall progress through the installer steps.
    Item {
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        width: 180
        height: 30

        Text {
            anchors.top: parent.top
            text: qsTr("Step %1 of %2").arg(Math.min(bar.current + 1, bar.stepCount)).arg(bar.stepCount)
            color: "#8C86A3"
            font.family: "Inter"
            font.pixelSize: 12
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 4
            radius: 2
            color: "#2A2440"

            Rectangle {
                height: parent.height
                radius: 2
                width: parent.width * Math.min(1, (bar.current + 1) / bar.stepCount)
                color: "#9660F8"
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            }
        }
    }

    // Buttons in the style of the desktop buttons: dark, thin border, icon and text. The
    // main action has the Choutes Project purple border.
    component NavButton: Rectangle {
        id: button
        property string label
        property string iconName
        property bool primary: false
        signal activated()

        // Inline components cannot use the ids of this file, so the helper is repeated.
        function plain(text) {
            return String(text).replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&")
        }

        implicitWidth: Math.max(96, content.implicitWidth + 28)
        implicitHeight: 34
        width: implicitWidth
        height: implicitHeight
        radius: 6
        opacity: enabled ? 1.0 : 0.4
        color: area.pressed ? "#3A2A66" : (area.containsMouse ? "#2E2A3D" : (primary ? "#2B2342" : "#232030"))
        border.width: 1
        border.color: primary || area.containsMouse ? "#9660F8" : "#3E3954"
        Behavior on color { ColorAnimation { duration: 100 } }

        Row {
            id: content
            anchors.centerIn: parent
            spacing: 8
            Kirigami.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                source: button.iconName
                visible: button.iconName !== ""
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: button.plain(button.label)
                color: "#EEECF6"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: button.primary ? Font.DemiBold : Font.Normal
            }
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

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        NavButton {
            label: ViewManager.quitLabel
            iconName: "dialog-cancel"
            enabled: ViewManager.quitEnabled
            visible: ViewManager.quitVisible && !bar.atEnd
            onActivated: ViewManager.quit()
        }

        NavButton {
            label: ViewManager.backLabel
            iconName: "go-previous"
            enabled: ViewManager.backEnabled
            visible: ViewManager.backAndNextVisible && !bar.atEnd
            onActivated: ViewManager.back()
        }

        NavButton {
            label: ViewManager.nextLabel
            iconName: "go-next"
            primary: true
            enabled: ViewManager.nextEnabled && !(bar.networkPending && bar.currentName === "Network")
            visible: ViewManager.backAndNextVisible && !bar.atEnd
            onActivated: ViewManager.next()
        }

        // Last page: the installer closes and the computer restarts (finished.conf:
        // restartNowMode always).
        NavButton {
            label: qsTr("Restart Now")
            iconName: "system-reboot"
            primary: true
            visible: bar.atEnd
            onActivated: ViewManager.quit()
        }
    }
}
