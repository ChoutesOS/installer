/*
    ChoutesOS Setup, Privacy (notesqml@privacy). What ChoutesOS does with your data: nothing is sent, there is
    no online account, and which servers the computer contacts and when. Information only.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    id: page
    picture: "shield"
    title: qsTr("Your privacy")
    subtitle: qsTr("ChoutesOS has no telemetry and no online account. This is everything your computer talks to, and when.")

    component Fact: Rectangle {
        id: fact
        property string glyph
        property string heading
        property string text
        property color tint: "#B79CFF"
        property color wash: "#241A40"
        radius: 16
        color: "#121219"
        border.width: 1
        border.color: "#1F1F2A"
        Rectangle {
            id: badge
            x: 24
            y: 24
            width: 48
            height: 48
            radius: 14
            color: fact.wash
            Glyph { anchors.centerIn: parent; width: 24; height: 24; kind: fact.glyph; tint: fact.tint }
        }
        Text {
            id: head
            anchors.left: badge.left
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.top: badge.bottom
            anchors.topMargin: 18
            text: fact.heading
            color: "#F3F3F7"
            font.family: "Poppins"
            font.pixelSize: 17
            font.weight: Font.DemiBold
            wrapMode: Text.WordWrap
        }
        Text {
            anchors.left: badge.left
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.top: head.bottom
            anchors.topMargin: 8
            text: fact.text
            color: "#A2A2B3"
            font.family: "Inter"
            font.pixelSize: 13
            lineHeight: 1.35
            wrapMode: Text.WordWrap
        }
    }

    Grid {
        id: grid
        anchors.fill: parent
        columns: 2
        spacing: 20
        readonly property real cellW: (width - spacing) / 2
        readonly property real cellH: Math.min(250, (height - spacing) / 2)
        Fact {
            width: grid.cellW; height: grid.cellH
            glyph: "eye-off"
            heading: qsTr("Nothing is collected")
            text: qsTr("No usage data, no crash reports and no list of your devices leave this computer. A report is made only when you ask for one, and you read it before you share it.")
        }
        Fact {
            width: grid.cellW; height: grid.cellH
            glyph: "user"
            tint: "#7DD3FC"; wash: "#0F2533"
            heading: qsTr("No online account")
            text: qsTr("You sign in with the account you create in this setup. Software, updates and Settings work without signing in anywhere.")
        }
        Fact {
            width: grid.cellW; height: grid.cellH
            glyph: "globe"
            tint: "#34D399"; wash: "#0E2A20"
            heading: qsTr("Who your computer talks to")
            text: qsTr("Updates and the kernel: the ChoutesOS servers and the Arch Linux archive. Apps: Flathub, only when you open Software or install an app. Nothing else runs in the background.")
        }
        Fact {
            width: grid.cellW; height: grid.cellH
            glyph: "lock"
            tint: "#FBBF24"; wash: "#2A2110"
            heading: qsTr("Your files stay yours")
            text: qsTr("Restore points keep the system safe during updates. They stay on this disk; your personal files are never uploaded.")
        }
    }
}
