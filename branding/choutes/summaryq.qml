/*
    ChoutesOS Setup, Ready to install (module summaryq; the page of pack 321, redesigned in pack 327).
    A red line about what happens to the disk, then one group for every stage: what was chosen (from
    the Calamares summary of each step) and, read-only, what the computer decided itself (§42: the kernel
    from the processor, Helium as the browser, the NVIDIA driver). "Show disk details" opens the full
    partition summary.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick
import QtQuick.Controls as Controls
import QtCore

SetupPage {
    id: page
    picture: "checklist"
    title: qsTr("Ready to install")
    subtitle: qsTr("Check these choices. ChoutesOS starts installing when you select Install.")

    Settings {
        id: machine
        location: "file:///run/choutes-cpu.conf"
    }
    readonly property string level: String(machine.value("level", "v1"))
    readonly property string nvidia: String(machine.value("nvidia", ""))
    property bool diskDetails: false

    function plain(html) {
        return String(html).replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]*>/g, "").replace(/&nbsp;/g, " ")
                           .replace(/&amp;/g, "&").replace(/\n\s*\n+/g, "\n").trim();
    }
    function isDisk(title) {
        var t = String(title).toLowerCase();
        return t.indexOf("partition") >= 0 || t.indexOf("disk") >= 0;
    }

    component Group: Rectangle {
        id: group
        property string heading
        default property alias rows: rowsColumn.data
        width: parent ? parent.width : 0
        implicitHeight: inner.implicitHeight + 40
        height: implicitHeight
        radius: 16
        color: "#121219"
        border.width: 1
        border.color: "#1F1F2A"
        Column {
            id: inner
            x: 22
            y: 20
            width: parent.width - 44
            spacing: 8
            Text {
                text: group.heading
                color: "#F3F3F7"
                font.family: "Poppins"
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
            Column {
                id: rowsColumn
                width: parent.width
                spacing: 3
            }
        }
    }
    component Line: Row {
        property string label
        property string value
        width: parent ? parent.width : 0
        spacing: 12
        Text {
            width: 160
            text: parent.label
            color: "#8A8AA0"
            font.family: "Inter"
            font.pixelSize: 13
        }
        Text {
            width: parent.width - 172
            text: parent.value
            color: "#F3F3F7"
            font.family: "Inter"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }

    Flickable {
        anchors.fill: parent
        contentHeight: column.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: column
            width: parent.width - 14
            spacing: 14

            Rectangle {
                width: parent.width
                height: warn.implicitHeight + 32
                radius: 14
                color: "#2A1218"
                border.width: 1
                border.color: "#6A2632"
                Glyph { x: 18; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; kind: "warning"; tint: "#F87171" }
                Text {
                    id: warn
                    x: 52
                    y: 16
                    width: parent.width - 70
                    text: qsTr("The disk is changed as shown under Disk. What is erased there cannot be brought back: make sure your files are backed up.")
                    color: "#FFD9DE"
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
            }

            // The choices of each step (language and region, keyboard, account, ...), except the disk.
            Repeater {
                model: config.summaryModel
                delegate: Group {
                    id: stepGroup
                    required property string title
                    required property string message
                    visible: !page.isDisk(title)
                    heading: title
                    Text {
                        width: parent.width
                        text: page.plain(stepGroup.message)
                        color: "#D6D6E0"
                        font.family: "Inter"
                        font.pixelSize: 13
                        lineHeight: 1.3
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // The disk: a short line, the full summary on request.
            Repeater {
                model: config.summaryModel
                delegate: Group {
                    id: diskGroup
                    required property string title
                    required property string message
                    visible: page.isDisk(title)
                    heading: qsTr("Disk")
                    Line { label: qsTr("File system"); value: qsTr("Btrfs, with restore points (fixed)") }
                    Line { label: qsTr("Boot loader"); value: qsTr("GRUB (fixed)") }
                    Text {
                        width: parent.width
                        visible: page.diskDetails
                        text: diskGroup.message
                        textFormat: Text.RichText
                        color: "#F3F3F7"
                        linkColor: "#B79CFF"
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        text: page.diskDetails ? qsTr("Hide disk details") : qsTr("Show disk details")
                        color: "#A78BFA"
                        font.family: "Inter"
                        font.pixelSize: 12
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.diskDetails = !page.diskDetails
                        }
                    }
                }
            }

            // Decided by the computer, not asked (§42.3, §42.5).
            Group {
                heading: qsTr("ChoutesOS for this computer")
                Line {
                    label: qsTr("Kernel")
                    value: page.level === "v3"
                           ? qsTr("ChoutesOS Modern, chosen for this processor (x86-64-v3); installed from this medium")
                           : qsTr("ChoutesOS LTS, chosen for this processor; installed from this medium")
                }
                Line { label: qsTr("Browser"); value: qsTr("Helium, the default browser, preinstalled") }
                Line {
                    label: qsTr("Graphics")
                    visible: page.nvidia !== ""
                    value: page.nvidia === "620" ? qsTr("NVIDIA driver 620 (open kernel modules)")
                         : page.nvidia === "580" ? qsTr("NVIDIA driver 580")
                         : qsTr("Open-source driver (Nouveau) for this older NVIDIA card")
                }
                Line {
                    label: qsTr("Everyday apps")
                    value: qsTr("Files, Software, Settings, Terminal, Text Editor, Calculator, Photos, Media Player, Music, Task Manager")
                }
            }
        }
    }
}
