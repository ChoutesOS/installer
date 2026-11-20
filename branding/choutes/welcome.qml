/*
    Choutes Project installer: the first page (module welcomeq). The logo, a short welcome, the
    language of the installer, what the computer still needs (when something is missing), and
    what makes Choutes Project different. The same look as the other pages of the installer:
    one centred column, cards with soft borders, and the Choutes Project purple.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: page
    color: "#15131F"

    property bool languagesOpen: false
    property string languageFilter: ""

    // The languages that match the search, as a plain list (rows that are only hidden confuse
    // the scrolling of a list): {label, englishLabel, index}.
    readonly property var languageList: {
        var out = [];
        if (!page.languagesOpen)
            return out;
        for (var i = 0; i < languageNames.count; i++) {
            var item = languageNames.itemAt(i);
            if (!item)
                continue;
            if (page.languageFilter === "" || item.label.toLowerCase().indexOf(page.languageFilter) >= 0
                    || item.englishLabel.toLowerCase().indexOf(page.languageFilter) >= 0)
                out.push({ label: item.label, englishLabel: item.englishLabel, index: i });
        }
        return out;
    }

    function openLanguages() {
        page.languageFilter = "";
        search.text = "";
        page.languagesOpen = true;
        search.forceActiveFocus();
        var index = config.localeIndex;
        Qt.callLater(function() { languages.positionViewAtIndex(index, ListView.Center); });
    }

    // The names of the languages (all of them, so the chosen one can be shown).
    Item {
        visible: false
        Repeater {
            id: languageNames
            model: config.languagesModel
            delegate: Item {
                required property string label
                required property string englishLabel
            }
        }
    }
    readonly property string currentLanguage: {
        var item = languageNames.count > 0 ? languageNames.itemAt(config.localeIndex) : null;
        return item ? item.label : "";
    }

    // Line icons of the installer, drawn as vectors.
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
            if (kind === "globe") {
                c.beginPath(); c.arc(12, 12, 9, 0, Math.PI * 2); c.stroke();
                c.beginPath(); c.moveTo(3, 12); c.lineTo(21, 12); c.stroke();
                c.beginPath(); c.ellipse(8, 3, 8, 18); c.stroke();
            } else if (kind === "gamepad") {
                c.beginPath(); c.roundedRect(2.5, 7, 19, 11, 5, 5); c.stroke();
                c.beginPath(); c.moveTo(7, 10.5); c.lineTo(7, 14.5); c.moveTo(5, 12.5); c.lineTo(9, 12.5); c.stroke();
                c.beginPath(); c.arc(15.5, 11.5, 1, 0, Math.PI * 2); c.fill();
                c.beginPath(); c.arc(18, 13.5, 1, 0, Math.PI * 2); c.fill();
            } else if (kind === "shield") {
                c.beginPath(); c.moveTo(12, 21.5);
                c.bezierCurveTo(12, 21.5, 20, 17.5, 20, 11.5);
                c.lineTo(20, 5); c.lineTo(12, 2.5); c.lineTo(4, 5); c.lineTo(4, 11.5);
                c.bezierCurveTo(4, 17.5, 12, 21.5, 12, 21.5); c.closePath(); c.stroke();
                c.beginPath(); c.moveTo(9, 12); c.lineTo(11, 14); c.lineTo(15, 10); c.stroke();
            } else if (kind === "sparkles") {
                c.beginPath(); c.moveTo(11, 3); c.lineTo(12.8, 8.2); c.lineTo(18, 10); c.lineTo(12.8, 11.8);
                c.lineTo(11, 17); c.lineTo(9.2, 11.8); c.lineTo(4, 10); c.lineTo(9.2, 8.2); c.closePath(); c.stroke();
                c.beginPath(); c.moveTo(18, 15); c.lineTo(18.8, 17.2); c.lineTo(21, 18); c.lineTo(18.8, 18.8);
                c.lineTo(18, 21); c.lineTo(17.2, 18.8); c.lineTo(15, 18); c.lineTo(17.2, 17.2); c.closePath(); c.stroke();
            } else if (kind === "help") {
                c.beginPath(); c.arc(12, 12, 9, 0, Math.PI * 2); c.stroke();
                c.beginPath(); c.moveTo(9.3, 9.3); c.bezierCurveTo(9.6, 6.6, 14.6, 6.6, 14.7, 9.6);
                c.bezierCurveTo(14.8, 11.6, 12, 11.8, 12, 14); c.stroke();
                c.beginPath(); c.arc(12, 17, 1, 0, Math.PI * 2); c.fill();
            } else if (kind === "heart") {
                c.beginPath(); c.moveTo(12, 20);
                c.bezierCurveTo(5, 15, 2.5, 11.5, 3.5, 8); c.bezierCurveTo(4.5, 4.5, 9.5, 3.5, 12, 7.5);
                c.bezierCurveTo(14.5, 3.5, 19.5, 4.5, 20.5, 8); c.bezierCurveTo(21.5, 11.5, 19, 15, 12, 20);
                c.closePath(); c.stroke();
            } else if (kind === "warning") {
                c.lineWidth = 1.8;
                c.beginPath(); c.moveTo(12, 3.5); c.lineTo(21, 19.5); c.lineTo(3, 19.5); c.closePath(); c.stroke();
                c.beginPath(); c.moveTo(12, 9.5); c.lineTo(12, 13.5); c.stroke();
                c.beginPath(); c.arc(12, 16.6, 1.1, 0, Math.PI * 2); c.fill();
            } else if (kind === "chevron") {
                c.beginPath(); c.moveTo(7, 9.5); c.lineTo(12, 14.5); c.lineTo(17, 9.5); c.stroke();
            } else if (kind === "check") {
                c.beginPath(); c.moveTo(6, 12.5); c.lineTo(10, 16.5); c.lineTo(18, 8); c.stroke();
            } else if (kind === "search") {
                c.beginPath(); c.arc(11, 11, 6.5, 0, Math.PI * 2); c.stroke();
                c.beginPath(); c.moveTo(16, 16); c.lineTo(20.5, 20.5); c.stroke();
            }
        }
    }

    // What makes Choutes Project different: an icon, a title, and one sentence.
    component Feature: Rectangle {
        id: feature
        property string kind
        property string title
        property string text
        height: 148
        radius: 16
        color: "#1A1726"
        border.width: 1
        border.color: "#2E2843"
        Rectangle {
            x: 18
            y: 18
            width: 42
            height: 42
            radius: 12
            color: "#262236"
            LineIcon {
                anchors.centerIn: parent
                kind: feature.kind
            }
        }
        Column {
            x: 18
            y: 74
            width: parent.width - 36
            spacing: 4
            Text {
                width: parent.width
                text: feature.title
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: feature.text
                color: "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }

    // A small link with an icon.
    component LinkPill: Rectangle {
        id: pill
        property string kind
        property string label
        property string url
        width: pillRow.implicitWidth + 28
        height: 34
        radius: 17
        color: pillArea.containsMouse ? "#2A2440" : "transparent"
        border.width: 1
        border.color: "#3A3450"
        Behavior on color { ColorAnimation { duration: 120 } }
        Row {
            id: pillRow
            anchors.centerIn: parent
            spacing: 8
            LineIcon {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                kind: pill.kind
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: pill.label
                color: "#EEECF6"
                font.family: "Inter"
                font.pixelSize: 13
            }
        }
        MouseArea {
            id: pillArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Qt.openUrlExternally(pill.url)
        }
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: content.height + 72
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            y: 40
            x: (flick.width - width) / 2
            width: Math.min(flick.width - 64, 720)
            spacing: 18

            // Logo and welcome, with the stick figure of Choutes Project saying hello.
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 18
                Image {
                    width: 92
                    height: 92
                    source: "logo.png"
                    sourceSize.width: 184
                    sourceSize.height: 184
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                }
                Rectangle {
                    width: 92
                    height: 92
                    radius: 46
                    color: "#F6F2FC"
                    Image {
                        anchors.fill: parent
                        anchors.margins: 3
                        source: "mascot-hello.png"
                        sourceSize.width: 320
                        sourceSize.height: 320
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }
                }
            }
            Column {
                width: parent.width
                spacing: 8
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Welcome to Choutes Project %1").arg(Branding.string(Branding.Version))
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 30
                    font.weight: Font.Bold
                    wrapMode: Text.WordWrap
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("A few questions, a few minutes, and your new computer is ready. Nothing is written to your disk until you confirm it on the Summary page.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 14
                    lineHeight: 1.3
                    wrapMode: Text.WordWrap
                }
            }
            Item { width: 1; height: 4 }

            // Language of the installer (and the first choice for the new system). A click
            // opens the list over the page.
            Rectangle {
                width: parent.width
                height: 76
                radius: 16
                color: languageArea.containsMouse ? "#1E1A2C" : "#1A1726"
                border.width: 1
                border.color: languageArea.containsMouse ? "#4A3A7A" : "#2E2843"
                Behavior on color { ColorAnimation { duration: 120 } }
                Rectangle {
                    id: languageIcon
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: 42
                    height: 42
                    radius: 12
                    color: "#262236"
                    LineIcon {
                        anchors.centerIn: parent
                        kind: "globe"
                    }
                }
                Column {
                    anchors.left: languageIcon.right
                    anchors.leftMargin: 14
                    anchors.right: languageButton.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Text {
                        text: qsTr("Language")
                        color: "#8C86A3"
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                    Text {
                        width: parent.width
                        text: page.currentLanguage
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                }
                Rectangle {
                    id: languageButton
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: languageButtonText.implicitWidth + 28
                    height: 32
                    radius: 16
                    color: "transparent"
                    border.width: 1
                    border.color: "#3A3450"
                    Text {
                        id: languageButtonText
                        anchors.centerIn: parent
                        text: qsTr("Change")
                        color: "#EEECF6"
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                }
                MouseArea {
                    id: languageArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.openLanguages()
                }
            }

            // What this computer still needs (only when something is missing).
            Rectangle {
                width: parent.width
                visible: !config.requirementsModel.satisfiedRequirements
                height: needs.implicitHeight + 36
                radius: 16
                color: config.requirementsModel.satisfiedMandatory ? "#2A2312" : "#2C1418"
                border.width: 1
                border.color: config.requirementsModel.satisfiedMandatory ? "#6B5420" : "#6B3340"
                Column {
                    id: needs
                    x: 18
                    y: 18
                    width: parent.width - 36
                    spacing: 10
                    Row {
                        spacing: 10
                        LineIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            kind: "warning"
                            tint: config.requirementsModel.satisfiedMandatory ? "#F5C46B" : "#FF9AA8"
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: config.requirementsModel.satisfiedMandatory
                                  ? qsTr("Choutes Project can be installed, but some things are not ideal")
                                  : qsTr("This computer cannot run Choutes Project yet")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                    }
                    Repeater {
                        model: config.unsatisfiedRequirements
                        delegate: Text {
                            required property string negatedText
                            required property string details
                            required property bool mandatory
                            width: needs.width
                            text: "•  " + negatedText + (details !== "" ? "  " + details : "")
                            color: mandatory ? "#FFC2CB" : "#F2DFB5"
                            font.family: "Inter"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // Why Choutes Project.
            Row {
                width: parent.width
                spacing: 14
                readonly property real cell: (width - spacing * 2) / 3
                Feature {
                    width: parent.cell
                    kind: "gamepad"
                    title: qsTr("Made for playing")
                    text: qsTr("Steam, Proton, and the latest drivers are ready the moment you log in.")
                }
                Feature {
                    width: parent.cell
                    kind: "shield"
                    title: qsTr("Private by design")
                    text: qsTr("No tracking and no telemetry. What you do stays on your computer.")
                }
                Feature {
                    width: parent.cell
                    kind: "sparkles"
                    title: qsTr("Yours to shape")
                    text: qsTr("Dark or light, your favourite colour, and thousands of apps in Software.")
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                LinkPill {
                    visible: config.supportUrl !== ""
                    kind: "help"
                    label: qsTr("Get Help")
                    url: config.supportUrl
                }
                LinkPill {
                    visible: config.donateUrl !== ""
                    kind: "heart"
                    label: qsTr("Support the Project")
                    url: config.donateUrl
                }
            }
        }
    }

    // The languages, over the page.
    Rectangle {
        anchors.fill: parent
        visible: page.languagesOpen
        color: Qt.rgba(0.04, 0.03, 0.08, 0.72)
        MouseArea {
            anchors.fill: parent
            onClicked: page.languagesOpen = false
            onWheel: (wheel) => wheel.accepted = true
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 560)
            height: Math.min(parent.height - 80, 580)
            radius: 18
            color: "#1A1726"
            border.width: 1
            border.color: "#4A3A7A"
            MouseArea { anchors.fill: parent }
            Column {
                id: pickerHead
                x: 20
                y: 20
                width: parent.width - 40
                spacing: 12
                Item {
                    width: parent.width
                    height: 28
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Language")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: closeText.implicitWidth + 28
                        height: 30
                        radius: 15
                        color: closeArea.containsMouse ? "#2A2440" : "transparent"
                        border.width: 1
                        border.color: "#3A3450"
                        Text {
                            id: closeText
                            anchors.centerIn: parent
                            text: qsTr("Close")
                            color: "#EEECF6"
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                        MouseArea {
                            id: closeArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.languagesOpen = false
                        }
                    }
                }
                Rectangle {
                    width: parent.width
                    height: 38
                    radius: 10
                    color: "#15131F"
                    border.width: 1
                    border.color: search.activeFocus ? "#7C46F3" : "#2E2843"
                    LineIcon {
                        id: searchIcon
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        kind: "search"
                        tint: "#8C86A3"
                    }
                    TextInput {
                        id: search
                        anchors.left: searchIcon.right
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#FFFFFF"
                        selectionColor: "#5B18E5"
                        font.family: "Inter"
                        font.pixelSize: 13
                        clip: true
                        onTextChanged: page.languageFilter = text.trim().toLowerCase()
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: search.text === ""
                            text: qsTr("Search for a language")
                            color: "#6E6A80"
                            font: search.font
                        }
                    }
                }
            }
            Text {
                anchors.centerIn: languages
                visible: page.languagesOpen && page.languageList.length === 0
                text: qsTr("No language found")
                color: "#8C86A3"
                font.family: "Inter"
                font.pixelSize: 13
            }
            ListView {
                id: languages
                anchors.top: pickerHead.bottom
                anchors.topMargin: 10
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                x: 12
                width: parent.width - 24
                clip: true
                spacing: 2
                model: page.languageList
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                delegate: Rectangle {
                    id: language
                    required property var modelData
                    readonly property string label: modelData.label
                    readonly property string englishLabel: modelData.englishLabel
                    readonly property bool chosen: modelData.index === config.localeIndex
                    width: languages.width - 8
                    height: 40
                    radius: 9
                    color: chosen ? "#2A1F4A" : (languageRowArea.containsMouse ? "#1E1A2C" : "transparent")
                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 56
                        text: language.label + (language.englishLabel !== language.label ? "  ·  " + language.englishLabel : "")
                        color: language.chosen ? "#FFFFFF" : "#DCD8EA"
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: language.chosen ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    LineIcon {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        kind: "check"
                        tint: "#9660F8"
                        visible: language.chosen
                    }
                    MouseArea {
                        id: languageRowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            config.localeIndex = language.modelData.index;
                            page.languagesOpen = false;
                        }
                    }
                }
            }
        }
    }
}
