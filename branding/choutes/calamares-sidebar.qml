/*
    ChoutesOS Setup: the bar at the top. The ChoutesOS logo and "ChoutesOS Setup" on the left; the stages on
    the right as numbered steps (a tick for the stages that are done, the current one in purple):
    Language — Network — Disk — Account — Privacy — Desktop — Install. Each Calamares step belongs to a stage.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0
import io.calamares.core 1.0

import QtQuick 2.15

Rectangle {
    id: top
    implicitHeight: 64
    height: 64
    color: "#0B0B10"

    readonly property int current: ViewManager.currentStepIndex
    readonly property var stages: [qsTr("Region"), qsTr("Network"), qsTr("Disk"), qsTr("Account"),
                                   qsTr("Privacy"), qsTr("Desktop"), qsTr("Install")]

    // Pack 336: the stage of each page by its place in settings.conf (welcomeq, localeq, keyboardq, network,
    // partition, usersq, privacy, desktop, summaryq, the installation, finishedq). The names of the pages were not
    // reliable (no stage was marked as done); 7 = everything done (the last page ticks every stage).
    readonly property var stageAt: [0, 0, 0, 1, 2, 3, 4, 5, 6, 6, 7]
    function stageOf(name) {
        var n = String(name).toLowerCase().replace(/&/g, "");
        if (n.indexOf("network") >= 0 || n.indexOf("internet") >= 0) return 1;
        if (n.indexOf("partition") >= 0 || n.indexOf("disk") >= 0) return 2;
        if (n.indexOf("user") >= 0 || n.indexOf("account") >= 0) return 3;
        if (n.indexOf("privacy") >= 0) return 4;
        if (n.indexOf("desktop") >= 0) return 5;
        if (n.indexOf("summary") >= 0 || n.indexOf("install") >= 0 || n.indexOf("ready") >= 0) return 6;
        if (n.indexOf("finish") >= 0 || n.indexOf("done") >= 0) return 7;
        return 0;
    }
    readonly property int stage: current >= 0 && current < stageAt.length && (names.count === 0 || names.count === stageAt.length)
                                 ? stageAt[current]
                                 : (current >= 0 && current < names.count && names.itemAt(current) ? stageOf(names.itemAt(current).name) : 0)

    Repeater {
        id: names
        model: ViewManager
        delegate: Item { property string name: display }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: "#1A1A24"
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 40
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12
        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: 28
            source: Qt.resolvedUrl("logo.svg")
            sourceSize.width: 56
            sourceSize.height: 56
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("ChoutesOS Setup")
            color: "#F3F3F7"
            font.family: "Poppins"
            font.pixelSize: 16
            font.weight: Font.DemiBold
        }
    }

    Row {
        id: steps
        anchors.right: parent.right
        anchors.rightMargin: 40
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        readonly property bool compact: top.width < 1240
        visible: top.width > 820

        Repeater {
            model: top.stages
            Row {
                spacing: 6
                readonly property bool isCurrent: index === top.stage
                readonly property bool isDone: index < top.stage
                Rectangle {
                    visible: index > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: steps.compact ? 12 : 22
                    height: 2
                    radius: 1
                    color: parent.isDone || parent.isCurrent ? "#7C3AED" : "#2A2A36"
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    radius: 12
                    color: parent.isDone ? "#7C3AED" : (parent.isCurrent ? "#241A40" : "transparent")
                    border.width: parent.isDone ? 0 : 2
                    border.color: parent.isCurrent ? "#8B5CF6" : "#34343F"
                    Text {
                        anchors.centerIn: parent
                        visible: !parent.parent.isDone
                        text: index + 1
                        color: parent.parent.isCurrent ? "#FFFFFF" : "#8A8AA0"
                        font.family: "Inter"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Glyph {
                        anchors.centerIn: parent
                        visible: parent.parent.isDone
                        width: 14
                        height: 14
                        kind: "check"
                        stroke: 2.6
                        tint: "#FFFFFF"
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !steps.compact || parent.isCurrent
                    text: modelData
                    color: parent.isCurrent ? "#FFFFFF" : (parent.isDone ? "#C9C9D6" : "#8A8AA0")
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: parent.isCurrent ? Font.DemiBold : Font.Normal
                }
            }
        }
    }
}
