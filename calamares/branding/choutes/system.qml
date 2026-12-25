/*
    Choutes Project installer page: the system (step 4, after Kernel). The desktop is always KDE
    Plasma (there is no desktop choice).
      - Startup: GRUB (every computer; snapshots in the boot menu) or systemd-boot (UEFI only; a
        simple, very fast start). The menu stays hidden unless another operating system is found.
      - Applications (pack 230): the main applications (ProtonPlus, Faugus Launcher, Haruna,
        Gwenview, Okular, and more) are on the installation medium and always come with the system;
        the others from Flathub are installed now (during the installation) or after it (at the
        first start with the internet).
    The packages come from the Choutes Project mirror (repo.choutes.com), with the Arch Linux
    Archive as the fallback; there is no choice of the download mirror (the maintainer, pack 225).
    The choices are written to /run/choutes-installer.conf (bootloader=, apps=) and applied by
    choices.sh, online-update.sh, and boot-choice.sh.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtCore

Rectangle {
    id: page
    color: "#15131F"

    property string bootloader: "grub"
    property string apps: "now"
    readonly property bool uefi: String(cpuInfo.value("uefi", "no")) === "yes"
    readonly property string bootChoice: (page.bootloader === "systemd-boot" && page.uefi) ? "systemd-boot" : "grub"

    Settings {
        id: cpuInfo
        location: "file:///run/choutes-cpu.conf"
    }
    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }

    function publish() {
        shared.setValue("bootloader", page.bootChoice);
        shared.setValue("apps", page.apps);
        shared.sync();
    }
    onBootChoiceChanged: publish()
    onAppsChanged: publish()

    Component.onCompleted: publish()

    // Small glyphs drawn as vectors.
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
            if (glyph.kind === "desktop") {
                c.rect(3, 4, 18, 12); c.stroke();
                c.beginPath(); c.moveTo(9, 20); c.lineTo(15, 20); c.moveTo(12, 16); c.lineTo(12, 20); c.stroke();
            } else if (glyph.kind === "console") {
                c.rect(3, 4, 18, 16); c.stroke();
                c.beginPath(); c.moveTo(7, 9); c.lineTo(10, 12); c.lineTo(7, 15); c.moveTo(12, 15); c.lineTo(17, 15); c.stroke();
            } else if (glyph.kind === "layers") {
                c.moveTo(12, 3); c.lineTo(21, 8); c.lineTo(12, 13); c.lineTo(3, 8); c.closePath(); c.stroke();
                c.beginPath(); c.moveTo(3, 12.5); c.lineTo(12, 17.5); c.lineTo(21, 12.5);
                c.moveTo(3, 16.5); c.lineTo(12, 21.5); c.lineTo(21, 16.5); c.stroke();
            } else if (glyph.kind === "bolt") {
                c.moveTo(13.5, 2.5); c.lineTo(5, 13.5); c.lineTo(11.5, 13.5);
                c.lineTo(10.5, 21.5); c.lineTo(19, 10.5); c.lineTo(12.5, 10.5); c.closePath(); c.stroke();
            } else if (glyph.kind === "globe") {
                c.arc(12, 12, 9, 0, Math.PI * 2); c.stroke();
                c.beginPath(); c.ellipse(8, 3, 8, 18); c.stroke();
                c.beginPath(); c.moveTo(3, 12); c.lineTo(21, 12); c.stroke();
            } else if (glyph.kind === "download") {
                c.moveTo(12, 3); c.lineTo(12, 15); c.stroke();
                c.beginPath(); c.moveTo(7, 10.5); c.lineTo(12, 15.5); c.lineTo(17, 10.5); c.stroke();
                c.beginPath(); c.moveTo(4, 17); c.lineTo(4, 20.5); c.lineTo(20, 20.5); c.lineTo(20, 17); c.stroke();
            } else if (glyph.kind === "clock") {
                c.arc(12, 12, 9, 0, Math.PI * 2); c.stroke();
                c.beginPath(); c.moveTo(12, 7); c.lineTo(12, 12); c.lineTo(15.5, 14); c.stroke();
            } else if (glyph.kind === "check") {
                c.lineWidth = 2.6;
                c.moveTo(6, 12.5); c.lineTo(10.5, 17); c.lineTo(18.5, 8); c.stroke();
            }
        }
    }

    // One choice of a section.
    component OptionCard: Rectangle {
        id: card
        property string title
        property string subtitle
        property string glyph
        property var points: []
        property bool possible: true
        property bool chosen: false
        property string badge: ""
        property bool badgeGood: true
        signal picked()
        implicitHeight: inner.height + 40
        radius: 18
        color: card.chosen ? "#211A36" : (area.containsMouse && card.possible ? "#1E1A2C" : "#1A1726")
        border.width: card.chosen ? 2 : 1
        border.color: card.chosen ? "#9660F8" : "#2E2843"
        opacity: card.possible ? 1.0 : 0.55
        clip: true
        Behavior on color { ColorAnimation { duration: 120 } }
        Rectangle {
            x: card.width - 130; y: -100; width: 220; height: 220; radius: 110
            color: "#7C46F3"
            opacity: card.chosen ? 0.15 : 0.0
            Behavior on opacity { NumberAnimation { duration: 160 } }
        }
        Column {
            id: inner
            x: 20; y: 20
            width: card.width - 40
            spacing: 10
            Item {
                width: parent.width
                height: 44
                Rectangle {
                    width: 44; height: 44; radius: 13
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: card.possible ? "#9660F8" : "#5A5470" }
                        GradientStop { position: 1.0; color: card.possible ? "#5B18E5" : "#3A3550" }
                    }
                    Glyph { anchors.centerIn: parent; width: 22; height: 22; kind: card.glyph }
                }
                Column {
                    x: 58
                    width: parent.width - 58 - 34
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text { text: card.title; color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 18; font.weight: Font.Bold }
                    Text { width: parent.width; text: card.subtitle; color: "#B4AFC8"; font.family: "Inter"; font.pixelSize: 12; elide: Text.ElideRight }
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24; height: 24; radius: 12
                    color: card.chosen ? "#7C46F3" : "transparent"
                    border.width: card.chosen ? 0 : 2
                    border.color: "#4A4363"
                    Glyph { anchors.centerIn: parent; width: 16; height: 16; kind: "check"; visible: card.chosen }
                }
            }
            Rectangle {
                visible: card.badge !== ""
                width: badgeText.implicitWidth + 18; height: 24; radius: 12
                color: card.badgeGood ? Qt.rgba(0.12, 0.54, 0.33, 0.22) : Qt.rgba(1, 1, 1, 0.08)
                border.width: 1
                border.color: card.badgeGood ? "#2FA66B" : Qt.rgba(1, 1, 1, 0.18)
                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: card.badge
                    color: card.badgeGood ? "#8FE3B6" : "#B4AFC8"
                    font.family: "Inter"; font.pixelSize: 11; font.weight: Font.DemiBold
                }
            }
            Repeater {
                model: card.points
                delegate: Row {
                    required property string modelData
                    width: parent ? parent.width : 0
                    spacing: 9
                    Rectangle { y: 6; width: 5; height: 5; radius: 2.5; color: "#9660F8" }
                    Text {
                        width: parent.width - 14
                        text: modelData
                        color: "#DCD8EA"; font.family: "Inter"; font.pixelSize: 12; lineHeight: 1.12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: card.possible
            cursorShape: card.possible ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: card.picked()
        }
    }

    // A section title.
    component Heading: Column {
        property string label
        property string text
        width: parent ? parent.width : 0
        spacing: 3
        Text { text: parent.label; color: "#9660F8"; font.family: "Inter"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.3; font.capitalization: Font.AllUppercase }
        Text { width: parent.width; text: parent.text; color: "#B4AFC8"; font.family: "Inter"; font.pixelSize: 13; wrapMode: Text.WordWrap }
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
            spacing: 18

            Column {
                width: parent.width
                spacing: 8
                Text { text: qsTr("System"); color: "#9660F8"; font.family: "Inter"; font.pixelSize: 12; font.weight: Font.Bold; font.letterSpacing: 1.4; font.capitalization: Font.AllUppercase }
                Text { width: parent.width; text: qsTr("How Choutes Project starts"); color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 28; font.weight: Font.Bold; wrapMode: Text.WordWrap }
                Text { width: parent.width; text: qsTr("The recommended choices are already made. Change them only when you want something else."); color: "#B4AFC8"; font.family: "Inter"; font.pixelSize: 14; wrapMode: Text.WordWrap }
            }

            Heading { label: qsTr("Startup"); text: qsTr("The boot loader starts Choutes Project. Its menu stays hidden and appears only when another operating system is found.") }
            Row {
                id: bootRow
                width: parent.width
                spacing: 14
                readonly property real w: (width - spacing) / 2
                readonly property real h: Math.max(grubCard.implicitHeight, sdCard.implicitHeight)
                OptionCard {
                    id: grubCard
                    width: bootRow.w; height: bootRow.h
                    title: qsTr("GRUB")
                    subtitle: qsTr("Works on every computer")
                    glyph: "layers"
                    chosen: page.bootChoice === "grub"
                    badge: qsTr("Recommended")
                    points: [qsTr("Restore points (snapshots) can be started from the boot menu"), qsTr("Finds Windows and other systems on every disk")]
                    onPicked: page.bootloader = "grub"
                }
                OptionCard {
                    id: sdCard
                    width: bootRow.w; height: bootRow.h
                    title: qsTr("systemd-boot")
                    subtitle: qsTr("Simple and very fast")
                    glyph: "bolt"
                    possible: page.uefi
                    chosen: page.bootChoice === "systemd-boot"
                    badge: page.uefi ? "" : qsTr("Needs a UEFI computer")
                    badgeGood: false
                    points: [qsTr("Starts the system directly (unified kernel images)"), qsTr("GRUB stays as a fallback. Not used with disk encryption")]
                    onPicked: page.bootloader = "systemd-boot"
                }
            }

            Heading { label: qsTr("Applications"); text: qsTr("ProtonPlus, Faugus Launcher, Haruna, Gwenview, Okular, Flatseal, KCalc, and Mission Center are on the installation medium and always come with Choutes Project. The other applications (Sober, Spotify, ONLYOFFICE, Prism Launcher, and more) come from Flathub.") }
            Row {
                id: appsRow
                width: parent.width
                spacing: 14
                readonly property real w: (width - spacing) / 2
                readonly property real h: Math.max(nowCard.implicitHeight, laterCard.implicitHeight)
                OptionCard {
                    id: nowCard
                    width: appsRow.w; height: appsRow.h
                    title: qsTr("Install now")
                    subtitle: qsTr("During the installation")
                    glyph: "download"
                    chosen: page.apps === "now"
                    badge: qsTr("Recommended")
                    points: [qsTr("Every application is ready at the first start"), qsTr("The installation takes longer, depending on the internet")]
                    onPicked: page.apps = "now"
                }
                OptionCard {
                    id: laterCard
                    width: appsRow.w; height: appsRow.h
                    title: qsTr("After the installation")
                    subtitle: qsTr("At the first start with the internet")
                    glyph: "clock"
                    chosen: page.apps === "later"
                    points: [qsTr("The installation is finished sooner"), qsTr("The other applications are installed in the background")]
                    onPicked: page.apps = "later"
                }
            }

        }
    }
}
