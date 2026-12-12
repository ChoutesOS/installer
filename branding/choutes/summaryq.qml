/*
    Choutes Project installer: Summary (module summaryq; it reads no settings file, so this file
    must be named summaryq.qml to be found in the branding). Everything that was chosen, one card
    for every step, and what happens when Install is pressed. The same look as the other pages
    of the installer.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick
import QtQuick.Controls as Controls
import QtCore

Rectangle {
    id: page
    color: "#15131F"

    component LineIcon: Canvas {
        id: icon
        property string kind
        property color tint: "#CDB8FF"
        width: 24
        height: 24
        onKindChanged: requestPaint()
        onTintChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            c.scale(icon.width / 24, icon.height / 24);
            c.strokeStyle = icon.tint;
            c.fillStyle = icon.tint;
            c.lineWidth = 2;
            c.lineCap = "round";
            c.lineJoin = "round";
            if (kind === "pin") {
                c.beginPath(); c.moveTo(12, 21.5);
                c.bezierCurveTo(12, 21.5, 19, 15, 19, 9.5); c.bezierCurveTo(19, 5.5, 15.9, 2.5, 12, 2.5);
                c.bezierCurveTo(8.1, 2.5, 5, 5.5, 5, 9.5); c.bezierCurveTo(5, 15, 12, 21.5, 12, 21.5);
                c.closePath(); c.stroke();
                c.beginPath(); c.arc(12, 9.5, 2.6, 0, Math.PI * 2); c.stroke();
            } else if (kind === "keyboard") {
                c.beginPath(); c.roundedRect(2.5, 5.5, 19, 13, 2.5, 2.5); c.stroke();
                c.beginPath(); c.moveTo(8, 15.3); c.lineTo(16, 15.3); c.stroke();
                c.lineWidth = 2.4;
                c.beginPath();
                for (var i = 0; i < 4; i++) { c.moveTo(6.5 + i * 3.7, 10); c.lineTo(6.6 + i * 3.7, 10); }
                c.stroke();
            } else if (kind === "disk") {
                c.beginPath(); c.roundedRect(3, 4, 18, 16, 2.5, 2.5); c.stroke();
                c.beginPath(); c.moveTo(3, 14); c.lineTo(21, 14); c.stroke();
                c.beginPath(); c.arc(17, 17, 1, 0, Math.PI * 2); c.fill();
            } else if (kind === "network") {
                c.beginPath(); c.arc(12, 19, 5, Math.PI * 1.25, Math.PI * 1.75); c.stroke();
                c.beginPath(); c.arc(12, 19, 10, Math.PI * 1.25, Math.PI * 1.75); c.stroke();
                c.beginPath(); c.arc(12, 19, 1.2, 0, Math.PI * 2); c.fill();
            } else if (kind === "warning") {
                c.lineWidth = 1.8;
                c.beginPath(); c.moveTo(12, 3.5); c.lineTo(21, 19.5); c.lineTo(3, 19.5); c.closePath(); c.stroke();
                c.beginPath(); c.moveTo(12, 9.5); c.lineTo(12, 13.5); c.stroke();
                c.beginPath(); c.arc(12, 16.6, 1.1, 0, Math.PI * 2); c.fill();
            } else {
                c.beginPath(); c.moveTo(6, 12.5); c.lineTo(10, 16.5); c.lineTo(18, 8); c.stroke();
            }
        }
    }

    // The icon of a step, from its name.
    function kindOf(title) {
        var t = String(title).toLowerCase();
        if (t.indexOf("partition") >= 0 || t.indexOf("disk") >= 0) return "disk";
        if (t.indexOf("keyboard") >= 0) return "keyboard";
        if (t.indexOf("location") >= 0 || t.indexOf("locale") >= 0 || t.indexOf("time") >= 0) return "pin";
        if (t.indexOf("network") >= 0) return "network";
        return "check";
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: content.height + 64
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            y: 32
            x: (flick.width - width) / 2
            width: Math.min(flick.width - 64, 720)
            spacing: 16

            Column {
                width: parent.width
                spacing: 6
                Text {
                    width: parent.width
                    text: qsTr("Ready to install")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: qsTr("Check your choices. Go back to change anything; nothing has been written to the disk yet.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            // What ChoutesOS installs on this computer (pack 311): decided by the computer, not asked.
            Settings {
                id: machine
                location: "file:///run/choutes-cpu.conf"
            }
            Rectangle {
                width: content.width
                height: machineText.implicitHeight + 36
                radius: 16
                color: "#1A1726"
                border.width: 1
                border.color: "#2E2843"
                Rectangle {
                    id: machineIcon
                    x: 18
                    y: 18
                    width: 40
                    height: 40
                    radius: 12
                    color: "#262236"
                    LineIcon {
                        anchors.centerIn: parent
                        kind: "check"
                    }
                }
                Column {
                    id: machineText
                    anchors.left: machineIcon.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    y: 18
                    spacing: 5
                    readonly property string level: String(machine.value("level", "v1"))
                    readonly property string nvidia: String(machine.value("nvidia", ""))
                    Text {
                        width: parent.width
                        text: qsTr("ChoutesOS for this computer")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    Text {
                        width: parent.width
                        text: "• " + (machineText.level === "v3"
                                      ? qsTr("Kernel, selected automatically: ChoutesOS Modern, because this processor meets every Modern requirement (x86-64-v3)")
                                      : qsTr("Kernel, selected automatically: ChoutesOS LTS, because this processor does not meet every Modern requirement (x86-64-v3)"))
                              + "\n• " + qsTr("File system: Btrfs, with restore points. Boot loader: GRUB")
                              + "\n• " + qsTr("Browser: Helium, the default browser, preinstalled")
                              + "\n• " + qsTr("Everyday apps: Files, Software, Settings, Terminal, Text Editor, Calculator, Photos, Media Player, Music, Task Manager")
                              + (machineText.nvidia === "620" ? "\n• " + qsTr("NVIDIA driver 620 (open kernel modules) for the NVIDIA graphics card")
                                 : machineText.nvidia === "580" ? "\n• " + qsTr("NVIDIA driver 580 for the NVIDIA graphics card")
                                 : machineText.nvidia === "old" ? "\n• " + qsTr("Open-source driver (Nouveau) for the older NVIDIA graphics card") : "")
                        color: "#B4AFC8"
                        font.family: "Inter"
                        font.pixelSize: 13
                        lineHeight: 1.3
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Repeater {
                model: config.summaryModel
                delegate: Rectangle {
                    id: card
                    required property string title
                    required property string message
                    width: content.width
                    height: Math.max(76, cardText.implicitHeight + 36)
                    radius: 16
                    color: "#1A1726"
                    border.width: 1
                    border.color: "#2E2843"
                    Rectangle {
                        id: cardIcon
                        x: 18
                        y: 18
                        width: 40
                        height: 40
                        radius: 12
                        color: "#262236"
                        LineIcon {
                            anchors.centerIn: parent
                            kind: page.kindOf(card.title)
                        }
                    }
                    Column {
                        id: cardText
                        anchors.left: cardIcon.right
                        anchors.leftMargin: 14
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        y: 18
                        spacing: 5
                        Text {
                            width: parent.width
                            text: card.title
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                            wrapMode: Text.WordWrap
                        }
                        Text {
                            width: parent.width
                            text: card.message
                            color: "#B4AFC8"
                            linkColor: "#CDB8FF"
                            font.family: "Inter"
                            font.pixelSize: 13
                            lineHeight: 1.25
                            wrapMode: Text.WordWrap
                            textFormat: Text.RichText
                        }
                    }
                }
            }

            // What Install does.
            Rectangle {
                width: parent.width
                height: noticeRow.implicitHeight + 32
                radius: 16
                color: "#2A2312"
                border.width: 1
                border.color: "#6B5420"
                Row {
                    id: noticeRow
                    x: 18
                    y: 16
                    width: parent.width - 36
                    spacing: 12
                    LineIcon {
                        kind: "warning"
                        tint: "#F5C46B"
                    }
                    Text {
                        width: parent.width - 36
                        text: qsTr("When you press Install, the disk is changed as shown above. This cannot be undone, so make sure your files are backed up.")
                        color: "#F2DFB5"
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
