/*
    ChoutesOS installer navigation bar: step progress, Back, Next and Cancel.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0
import io.calamares.core 1.0

import QtQuick 2.15

Rectangle {
    id: bar
    height: 64
    color: "#15131F"

    readonly property int stepCount: Math.max(1, stepCounter.count)
    readonly property int current: ViewManager.currentStepIndex

    // Counts the steps; the steps are added after the window is created.
    Repeater {
        id: stepCounter
        model: ViewManager
        delegate: Item { }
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
        id: progress
        anchors.left: parent.left
        anchors.leftMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        width: 180
        height: 30

        Text {
            id: progressLabel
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
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#5B18E5" }
                    GradientStop { position: 1.0; color: "#9660F8" }
                }
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            }
        }
    }

    component NavButton: Rectangle {
        id: button
        property string label
        property bool primary: false
        property bool subtle: false
        signal activated()

        // Inline components cannot use the ids of this file, so the helper is repeated.
        function plain(text) {
            return String(text).replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&")
        }

        implicitWidth: Math.max(104, buttonLabel.implicitWidth + 40)
        implicitHeight: 36
        width: implicitWidth
        height: implicitHeight
        radius: 10
        opacity: enabled ? 1.0 : 0.45
        color: {
            if (primary)
                return area.pressed ? "#4A12BD" : (area.containsMouse ? "#6A2AF0" : "#5B18E5")
            if (subtle)
                return area.containsMouse ? "#221D33" : "transparent"
            return area.pressed ? "#16131F" : (area.containsMouse ? "#262238" : "#1C1929")
        }
        border.width: subtle ? 0 : 1
        border.color: primary ? "#7C46F3" : "#3A3354"
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            id: buttonLabel
            anchors.centerIn: parent
            text: button.plain(button.label)
            color: button.primary ? "#FFFFFF" : (button.subtle ? "#B4AFC8" : "#EEECF6")
            font.family: "Inter"
            font.pixelSize: 13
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

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        NavButton {
            label: ViewManager.quitLabel
            subtle: true
            enabled: ViewManager.quitEnabled
            visible: ViewManager.quitVisible
            onActivated: ViewManager.quit()
        }

        Item {
            width: 6
            height: 1
            visible: ViewManager.quitVisible && ViewManager.backAndNextVisible
        }

        NavButton {
            label: ViewManager.backLabel
            enabled: ViewManager.backEnabled
            visible: ViewManager.backAndNextVisible
            onActivated: ViewManager.back()
        }

        NavButton {
            label: ViewManager.nextLabel
            primary: true
            enabled: ViewManager.nextEnabled
            visible: ViewManager.backAndNextVisible
            onActivated: ViewManager.next()
        }
    }
}
