/*
    Choutes Project installer page: the system (step 4, after Kernel).
      - Desktop: KDE Plasma (the Choutes Project desktop), or No desktop (a text console; the first
        account is made at the first start, KDE Plasma stays installed and can be turned on later
        with "choutes desktop on").
      - Startup: GRUB (every computer; snapshots in the boot menu) or systemd-boot (UEFI only; a
        simple, very fast start). The menu stays hidden unless another operating system is found.
      - Download server: where the packages of the installation and of later updates come from.
        Every server carries the same fixed date of Choutes Project; the page measures which
        servers answer from here and how fast.
    The choices are written to /run/choutes-installer.conf (desktop=, bootloader=, server=,
    serverorder=) and applied by choices.sh, post-install.sh, and boot-choice.sh.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtCore

Rectangle {
    id: page
    color: "#15131F"

    property string desktop: "plasma"
    property string bootloader: "grub"
    property string server: "auto"
    readonly property bool uefi: String(cpuInfo.value("uefi", "no")) === "yes"
    readonly property string snapshot: String(cpuInfo.value("snapshot", ""))
    readonly property string bootChoice: (page.bootloader === "systemd-boot" && page.uefi) ? "systemd-boot" : "grub"

    // The servers: every one serves the Arch Linux Archive layout (repos/YYYY/MM/DD/...).
    readonly property var servers: [
        { key: "choutes", title: qsTr("Choutes Project mirror"), area: qsTr("Cloudflare network: near you in every country"), base: "https://repo.choutes.com/archive" },
        { key: "archive", title: qsTr("Arch Linux Archive"), area: qsTr("Europe; the archive of Arch Linux itself, for every country"), base: "https://archive.archlinux.org" },
        { key: "asia", title: qsTr("Asia"), area: qsTr("Malaysia, Singapore, Indonesia, Thailand, Philippines, Vietnam, Cambodia, China, Japan, Korea, India"), base: "https://asia.archive.pkgbuild.com" },
        { key: "europe", title: qsTr("Europe"), area: qsTr("Europe, the Middle East, and Africa"), base: "https://europe.archive.pkgbuild.com" },
        { key: "america", title: qsTr("America"), area: qsTr("North, Central, and South America"), base: "https://america.archive.pkgbuild.com" }
    ]
    // Measured answer times in milliseconds (-1: no answer, undefined: still measuring).
    property var ms: ({})
    property int measuring: 0

    Settings {
        id: cpuInfo
        location: "file:///run/choutes-cpu.conf"
    }
    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }

    function order() {
        var answered = [], rest = [];
        for (var i = 0; i < page.servers.length; i++) {
            var k = page.servers[i].key;
            var t = page.ms[k];
            if (t !== undefined && t >= 0) answered.push(k); else rest.push(k);
        }
        answered.sort(function (a, b) { return page.ms[a] - page.ms[b]; });
        if (page.server !== "auto") {
            answered = answered.filter(function (k) { return k !== page.server; });
            rest = rest.filter(function (k) { return k !== page.server; });
            return [page.server].concat(answered, rest);
        }
        return answered.concat(rest);
    }
    function publish() {
        shared.setValue("desktop", page.desktop);
        shared.setValue("bootloader", page.bootChoice);
        shared.setValue("server", page.server);
        shared.setValue("serverorder", page.order().join(","));
        shared.sync();
    }
    onDesktopChanged: publish()
    onBootChoiceChanged: publish()
    onServerChanged: publish()
    onMsChanged: publish()

    function measure() {
        page.ms = ({});
        for (var i = 0; i < page.servers.length; i++)
            probe(page.servers[i]);
    }
    function probe(s) {
        var url = s.base + "/repos/" + (page.snapshot !== "" ? page.snapshot + "/core/os/x86_64/core.db" : "");
        var xhr = new XMLHttpRequest();
        var started = Date.now();
        var done = false;
        page.measuring++;
        function finish(value) {
            if (done) return;
            done = true;
            page.measuring--;
            var next = Object.assign({}, page.ms);
            next[s.key] = value;
            page.ms = next;
        }
        xhr.onreadystatechange = function () {
            if (xhr.readyState === XMLHttpRequest.DONE)
                finish(xhr.status >= 200 && xhr.status < 400 ? Math.max(1, Date.now() - started) : -1);
        };
        var limit = Qt.createQmlObject('import QtQuick; Timer { interval: 8000; repeat: false }', page);
        limit.triggered.connect(function () { if (!done) { xhr.abort(); finish(-1); } limit.destroy(); });
        limit.start();
        xhr.open("HEAD", url);
        xhr.send();
    }
    Component.onCompleted: { publish(); measure(); }
    // The network may come up only on the Network page: measure again when the page is shown.
    onVisibleChanged: if (visible) measure()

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
                Text { width: parent.width; text: qsTr("How Choutes Project starts and where it gets its updates"); color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 28; font.weight: Font.Bold; wrapMode: Text.WordWrap }
                Text { width: parent.width; text: qsTr("The recommended choices are already made. Change them only when you want something else."); color: "#B4AFC8"; font.family: "Inter"; font.pixelSize: 14; wrapMode: Text.WordWrap }
            }

            Heading { label: qsTr("Desktop"); text: qsTr("What you see after the computer starts.") }
            Row {
                id: desktopRow
                width: parent.width
                spacing: 14
                readonly property real w: (width - spacing) / 2
                readonly property real h: Math.max(plasmaCard.implicitHeight, noneCard.implicitHeight)
                OptionCard {
                    id: plasmaCard
                    width: desktopRow.w; height: desktopRow.h
                    title: qsTr("KDE Plasma")
                    subtitle: qsTr("The Choutes Project desktop")
                    glyph: "desktop"
                    chosen: page.desktop === "plasma"
                    badge: qsTr("Recommended")
                    points: [qsTr("Windows, panel, Software, games, and every Choutes Project app"), qsTr("Your account is made at the first start (Plasma Setup)")]
                    onPicked: page.desktop = "plasma"
                }
                OptionCard {
                    id: noneCard
                    width: desktopRow.w; height: desktopRow.h
                    title: qsTr("No desktop")
                    subtitle: qsTr("A text console, for servers and experts")
                    glyph: "console"
                    chosen: page.desktop === "none"
                    points: [qsTr("Your account is made in the text console at the first start"), qsTr("KDE Plasma stays installed: turn it on later with choutes desktop on")]
                    onPicked: page.desktop = "none"
                }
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

            Heading { label: qsTr("Download server"); text: qsTr("Every server has the same tested packages of Choutes Project. Automatic uses the fastest that answers from here.") }
            Column {
                width: parent.width
                spacing: 8
                Repeater {
                    model: [{ key: "auto", title: qsTr("Automatic"), area: qsTr("The fastest servers first, the others as a fallback"), base: "" }].concat(page.servers)
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property bool chosen: page.server === modelData.key
                        readonly property var time: modelData.key === "auto" ? undefined : page.ms[modelData.key]
                        readonly property bool dead: time !== undefined && time < 0
                        width: parent.width
                        height: 58
                        radius: 14
                        color: chosen ? "#211A36" : (rowArea.containsMouse ? "#1E1A2C" : "#1A1726")
                        border.width: chosen ? 2 : 1
                        border.color: chosen ? "#9660F8" : "#2E2843"
                        Rectangle {
                            x: 14; anchors.verticalCenter: parent.verticalCenter
                            width: 32; height: 32; radius: 10
                            color: "#262236"
                            Glyph { anchors.centerIn: parent; width: 18; height: 18; kind: "globe"; tint: "#CDB8FF" }
                        }
                        Column {
                            x: 58; anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 58 - 170
                            spacing: 2
                            Text { text: row.modelData.title; color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
                            Text { width: parent.width; text: row.modelData.area; color: "#B4AFC8"; font.family: "Inter"; font.pixelSize: 11; elide: Text.ElideRight }
                        }
                        Text {
                            anchors.right: mark.left; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.key === "auto" ? (page.measuring > 0 ? qsTr("Measuring…") : "")
                                  : (row.time === undefined ? qsTr("Measuring…") : (row.dead ? qsTr("No answer") : qsTr("%1 ms").arg(row.time)))
                            color: row.dead ? "#E58A8A" : (row.time !== undefined && row.time < 400 ? "#8FE3B6" : "#DCD8EA")
                            font.family: "Inter"; font.pixelSize: 12; font.weight: Font.DemiBold
                        }
                        Rectangle {
                            id: mark
                            anchors.right: parent.right; anchors.rightMargin: 16; anchors.verticalCenter: parent.verticalCenter
                            width: 22; height: 22; radius: 11
                            color: row.chosen ? "#7C46F3" : "transparent"
                            border.width: row.chosen ? 0 : 2
                            border.color: "#4A4363"
                            Glyph { anchors.centerIn: parent; width: 15; height: 15; kind: "check"; visible: row.chosen }
                        }
                        MouseArea {
                            id: rowArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.server = row.modelData.key
                        }
                    }
                }
                Text {
                    width: parent.width
                    text: qsTr("A server without an answer is used only when the others fail. You can test again: ") + "<a href=\"again\">" + qsTr("measure again") + "</a>"
                    textFormat: Text.StyledText
                    linkColor: "#CDB8FF"
                    color: "#8F89A6"; font.family: "Inter"; font.pixelSize: 12; wrapMode: Text.WordWrap
                    onLinkActivated: page.measure()
                }
            }
        }
    }
}
