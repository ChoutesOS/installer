/*
    ChoutesOS Setup: the top bar (pack 321, in the ChoutesOS 27 design). The ChoutesOS logo and
    "ChoutesOS Setup" on the left; the seven stages on the right, joined by thin lines:
    Region — Network — Disk — Account — Privacy — Desktop — Install. Each Calamares step belongs to one
    stage; the stage of the current step is white, the stages before it have a purple dot.
    Shown at the top of the window (branding.desc: sidebar: qml,north).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0
import io.calamares.core 1.0

import QtQuick 2.15

Rectangle {
    id: top
    implicitHeight: 56
    height: 56
    color: "#0F0E14"

    readonly property color accent: "#8B5CF6"
    readonly property int current: ViewManager.currentStepIndex
    readonly property var stages: [qsTr("Region"), qsTr("Network"), qsTr("Disk"), qsTr("Account"),
                                   qsTr("Privacy"), qsTr("Desktop"), qsTr("Install")]

    // The stage (0..6) of a Calamares step, from its name (the names of the modules and of the
    // notesqml pages: Network, Privacy, Desktop).
    function stageOf(name) {
        var n = String(name).toLowerCase().replace(/&/g, "");
        if (n.indexOf("network") >= 0 || n.indexOf("internet") >= 0) return 1;
        if (n.indexOf("partition") >= 0 || n.indexOf("disk") >= 0) return 2;
        if (n.indexOf("user") >= 0 || n.indexOf("account") >= 0) return 3;
        if (n.indexOf("privacy") >= 0) return 4;
        if (n.indexOf("desktop") >= 0) return 5;
        if (n.indexOf("summary") >= 0 || n.indexOf("install") >= 0 || n.indexOf("finish") >= 0
                || n.indexOf("ready") >= 0) return 6;
        return 0;      // Welcome (language), Location, Keyboard
    }
    readonly property int stage: current >= 0 && current < names.count && names.itemAt(current)
                                 ? stageOf(names.itemAt(current).name) : 0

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
        color: "#1F1D29"
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 48
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
            source: "file:///usr/share/icons/hicolor/scalable/apps/choutesos.svg"
            sourceSize.width: 40
            sourceSize.height: 40
            fillMode: Image.PreserveAspectFit
            smooth: true
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("ChoutesOS Setup")
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 48
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        visible: top.width > 760

        Repeater {
            model: top.stages
            Row {
                spacing: 8
                readonly property bool isCurrent: index === top.stage
                readonly property bool isDone: index < top.stage
                Rectangle {           // line before the stage
                    visible: index > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 1
                    color: parent.isDone || parent.isCurrent ? "#6D4BC2" : "#3A3746"
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 6
                    radius: 3
                    color: parent.isDone || parent.isCurrent ? top.accent : "#4A4758"
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: parent.isCurrent ? "#FFFFFF" : (parent.isDone ? "#C9C5D6" : "#8E8A9C")
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: parent.isCurrent ? Font.DemiBold : Font.Normal
                }
            }
        }
    }
}
