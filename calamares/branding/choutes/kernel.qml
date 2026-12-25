/*
    Choutes Project installer page: the kernel (step 3, after Network).
    Two Choutes Project kernels: Modern (the newest kernel, built for x86-64-v3 processors) and
    LTS (long-term support, for every x86-64 processor). The recommended one for this processor
    is chosen when the user does not choose; Modern can be chosen only on x86-64-v3 processors.
    The choice is written to /run/choutes-installer.conf (kernel=modern|lts) and read by
    online-update.sh, which installs the kernel from the internet during the installation.
    The installation medium itself starts with the Arch Linux LTS kernel; that kernel is not
    installed on the new system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtCore

Rectangle {
    id: page
    color: "#15131F"

    // "auto" (the recommended one for this processor), "modern" or "lts".
    property string kernel: "auto"
    readonly property bool modernCpu: String(cpuInfo.value("level", "v1")) === "v3"
    readonly property string kernelRecommended: page.modernCpu ? "modern" : "lts"
    readonly property string kernelChoice: (page.kernel === "lts" || (page.kernel === "modern" && page.modernCpu)) ? page.kernel : page.kernelRecommended

    // The processor level, written by choutes-install before the installer starts.
    Settings {
        id: cpuInfo
        location: "file:///run/choutes-cpu.conf"
    }
    // Shared with the Network page, the navigation bar, and online-update.sh.
    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }
    function publish() {
        shared.setValue("kernel", page.kernelChoice);
        shared.sync();
    }
    onKernelChoiceChanged: publish()
    Component.onCompleted: publish()

    // A small glyph drawn as vectors: "bolt" (Modern), "shield" (LTS), "chip" (processor), "check".
    component Glyph: Canvas {
        id: glyph
        property string kind
        property color tint: "#FFFFFF"
        width: 26
        height: 26
        onKindChanged: requestPaint()
        onTintChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            var s = width / 24;
            c.scale(s, s);
            c.strokeStyle = glyph.tint;
            c.fillStyle = glyph.tint;
            c.lineWidth = 1.9;
            c.lineCap = "round";
            c.lineJoin = "round";
            c.beginPath();
            if (glyph.kind === "bolt") {
                c.moveTo(13.5, 2.5); c.lineTo(5, 13.5); c.lineTo(11.5, 13.5);
                c.lineTo(10.5, 21.5); c.lineTo(19, 10.5); c.lineTo(12.5, 10.5); c.closePath();
                c.stroke();
            } else if (glyph.kind === "shield") {
                c.moveTo(12, 2.5); c.lineTo(20, 5.5); c.lineTo(20, 11.5);
                c.bezierCurveTo(20, 16.5, 16.5, 20, 12, 21.5);
                c.bezierCurveTo(7.5, 20, 4, 16.5, 4, 11.5);
                c.lineTo(4, 5.5); c.closePath();
                c.stroke();
                c.beginPath();
                c.moveTo(8.5, 12); c.lineTo(11, 14.5); c.lineTo(15.5, 9.5);
                c.stroke();
            } else if (glyph.kind === "chip") {
                c.rect(6.5, 6.5, 11, 11);
                c.stroke();
                c.beginPath();
                var pins = [9.5, 14.5];
                for (var i = 0; i < pins.length; i++) {
                    var p = pins[i];
                    c.moveTo(p, 3); c.lineTo(p, 6.5);
                    c.moveTo(p, 17.5); c.lineTo(p, 21);
                    c.moveTo(3, p); c.lineTo(6.5, p);
                    c.moveTo(17.5, p); c.lineTo(21, p);
                }
                c.stroke();
            } else if (glyph.kind === "check") {
                c.lineWidth = 2.6;
                c.moveTo(6, 12.5); c.lineTo(10.5, 17); c.lineTo(18.5, 8);
                c.stroke();
            }
        }
    }

    // One kernel to choose.
    component KernelCard: Rectangle {
        id: card
        property string key
        property string title
        property string subtitle
        property string glyph
        property var points: []
        property bool possible: true
        // Inline components cannot use the ids of this file: the state comes from outside.
        property bool chosen: false
        property bool recommended: false
        signal picked()
        implicitHeight: inner.height + 48

        radius: 20
        color: card.chosen ? "#211A36" : (cardArea.containsMouse && card.possible ? "#1E1A2C" : "#1A1726")
        border.width: card.chosen ? 2 : 1
        border.color: card.chosen ? "#9660F8" : "#2E2843"
        opacity: card.possible ? 1.0 : 0.55
        Behavior on color { ColorAnimation { duration: 120 } }

        // A soft purple light in the corner of the chosen card.
        Rectangle {
            x: card.width - 150
            y: -110
            width: 240
            height: 240
            radius: 120
            color: "#7C46F3"
            opacity: card.chosen ? 0.16 : 0.0
            Behavior on opacity { NumberAnimation { duration: 160 } }
        }

        Column {
            id: inner
            x: 24
            y: 24
            width: card.width - 48
            spacing: 14

            Item {
                width: parent.width
                height: 52
                Rectangle {
                    id: tile
                    width: 52
                    height: 52
                    radius: 15
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: card.possible ? "#9660F8" : "#5A5470" }
                        GradientStop { position: 1.0; color: card.possible ? "#5B18E5" : "#3A3550" }
                    }
                    Glyph {
                        anchors.centerIn: parent
                        kind: card.glyph
                    }
                }
                // The choice: a round mark on the right.
                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 26
                    height: 26
                    radius: 13
                    color: card.chosen ? "#7C46F3" : "transparent"
                    border.width: card.chosen ? 0 : 2
                    border.color: "#4A4363"
                    Glyph {
                        anchors.centerIn: parent
                        width: 18
                        height: 18
                        kind: "check"
                        visible: card.chosen
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 6
                Text {
                    text: card.title
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 22
                    font.weight: Font.Bold
                }
                Text {
                    width: parent.width
                    text: card.subtitle
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            // Recommended, or not possible on this processor.
            Rectangle {
                visible: card.recommended || !card.possible
                width: badge.implicitWidth + 20
                height: 26
                radius: 13
                color: card.possible ? Qt.rgba(0.12, 0.54, 0.33, 0.22) : Qt.rgba(1, 1, 1, 0.08)
                border.width: 1
                border.color: card.possible ? "#2FA66B" : Qt.rgba(1, 1, 1, 0.18)
                Text {
                    id: badge
                    anchors.centerIn: parent
                    text: card.possible ? qsTr("Recommended for this computer") : qsTr("Needs an x86-64-v3 processor")
                    color: card.possible ? "#8FE3B6" : "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            Rectangle { width: parent.width; height: 1; color: "#2E2843" }

            Repeater {
                model: card.points
                delegate: Row {
                    required property string modelData
                    width: parent ? parent.width : 0
                    spacing: 10
                    Rectangle {
                        y: 6
                        width: 6
                        height: 6
                        radius: 3
                        color: "#9660F8"
                    }
                    Text {
                        width: parent.width - 16
                        text: modelData
                        color: "#DCD8EA"
                        font.family: "Inter"
                        font.pixelSize: 13
                        lineHeight: 1.15
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        MouseArea {
            id: cardArea
            anchors.fill: parent
            hoverEnabled: true
            enabled: card.possible
            cursorShape: card.possible ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: card.picked()
        }
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: content.height + 64
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: content
            y: 32
            x: (flick.width - width) / 2
            width: Math.min(flick.width - 64, 980)
            spacing: 22

            Column {
                width: parent.width
                spacing: 8
                Text {
                    text: qsTr("Kernel")
                    color: "#9660F8"
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.4
                    font.capitalization: Font.AllUppercase
                }
                Text {
                    width: parent.width
                    text: qsTr("Choose the kernel for this computer")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 28
                    font.weight: Font.Bold
                    wrapMode: Text.WordWrap
                }
                Text {
                    width: parent.width
                    text: qsTr("The kernel is the heart of the system: it runs your hardware. Both kernels are made by Choutes Project for games and daily use, and are installed from the internet. You can change it later in Kernel Manager.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 14
                    lineHeight: 1.2
                    wrapMode: Text.WordWrap
                }
            }

            Row {
                id: cards
                width: parent.width
                spacing: 16
                readonly property real cardWidth: (width - spacing) / 2
                readonly property real cardHeight: Math.max(modernCard.implicitHeight, ltsCard.implicitHeight, 300)

                KernelCard {
                    id: modernCard
                    width: cards.cardWidth
                    height: cards.cardHeight
                    key: "modern"
                    title: qsTr("Modern")
                    subtitle: qsTr("The newest Choutes Project kernel")
                    glyph: "bolt"
                    possible: page.modernCpu
                    chosen: page.kernelChoice === "modern"
                    recommended: page.kernelRecommended === "modern"
                    points: [
                        qsTr("Built for processors with x86-64-v3 (AVX2)"),
                        qsTr("The best performance in games and heavy work"),
                        qsTr("Support for the newest hardware first")
                    ]
                    onPicked: page.kernel = "modern"
                }
                KernelCard {
                    id: ltsCard
                    width: cards.cardWidth
                    height: cards.cardHeight
                    key: "lts"
                    title: qsTr("LTS")
                    subtitle: qsTr("The long-term support Choutes Project kernel")
                    glyph: "shield"
                    chosen: page.kernelChoice === "lts"
                    recommended: page.kernelRecommended === "lts"
                    points: [
                        qsTr("Works on every 64-bit Intel and AMD processor"),
                        qsTr("The most compatible and the steadiest"),
                        qsTr("Fewer changes, supported for years")
                    ]
                    onPicked: page.kernel = "lts"
                }
            }

            // The processor of this computer.
            Rectangle {
                width: parent.width
                height: cpuRow.height + 32
                radius: 16
                color: "#1A1726"
                border.width: 1
                border.color: "#2E2843"
                Row {
                    id: cpuRow
                    x: 18
                    y: 16
                    width: parent.width - 36
                    spacing: 14
                    Rectangle {
                        width: 40
                        height: 40
                        radius: 12
                        color: "#262236"
                        Glyph {
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            kind: "chip"
                            tint: "#CDB8FF"
                        }
                    }
                    Column {
                        width: parent.width - 54
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            width: parent.width
                            text: page.modernCpu ? qsTr("This processor supports x86-64-v3") : qsTr("This processor does not support x86-64-v3")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            wrapMode: Text.WordWrap
                        }
                        Text {
                            width: parent.width
                            text: page.modernCpu
                                  ? qsTr("Both kernels work here. Modern is recommended; choose LTS if you prefer the steadiest kernel.")
                                  : qsTr("The LTS kernel is used. It runs well on this processor.")
                            color: "#B4AFC8"
                            font.family: "Inter"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }
}
