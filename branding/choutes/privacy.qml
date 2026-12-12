/*
    ChoutesOS Setup, Privacy (notesqml@privacy; pack 321, in the ChoutesOS 27 design). What ChoutesOS
    does with your data: nothing is sent, there is no online account (directive §39), and which servers the
    computer contacts and when. Information only: there is nothing to switch off.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    id: page
    picture: "shield"
    title: qsTr("Your privacy")
    subtitle: qsTr("ChoutesOS has no telemetry and no online account. Here is everything your PC talks to, and when.")

    component Fact: Rectangle {
        property string heading
        property string text
        width: parent ? parent.width : 0
        implicitHeight: col.implicitHeight + 24
        height: implicitHeight
        radius: 6
        color: "#17171F"
        Column {
            id: col
            x: 14
            y: 12
            width: parent.width - 28
            spacing: 4
            Text { text: parent.parent.heading; color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 13; font.weight: Font.DemiBold }
            Text { width: parent.width; text: parent.parent.text; color: "#A2A2B3"; font.family: "Inter"; font.pixelSize: 12; wrapMode: Text.WordWrap; lineHeight: 1.25 }
        }
    }

    Column {
        width: parent.width
        spacing: 10
        Fact {
            heading: qsTr("Nothing is collected")
            text: qsTr("No usage data, no crash reports and no device list leave this PC. Diagnostics are made only when you ask for them in Settings, and you see them before you share them.")
        }
        Fact {
            heading: qsTr("No account needed")
            text: qsTr("You sign in with the local user you create on the next page. Software, updates and Settings work without any online account.")
        }
        Fact {
            heading: qsTr("Who your PC talks to")
            text: qsTr("ChoutesOS updates and the kernel: packages.choutes.com and the Arch Linux archive. Apps: Flathub, only when you open Software or install an app. Nothing else runs in the background.")
        }
        Fact {
            heading: qsTr("Your files stay yours")
            text: qsTr("Restore points keep the system safe during updates; your personal files are never uploaded anywhere.")
        }
    }
}
