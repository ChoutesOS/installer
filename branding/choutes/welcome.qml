/*
    ChoutesOS Setup, Region (module welcomeq; pack 321, in the ChoutesOS 27 design): the language
    of ChoutesOS, as a searchable list, and what this computer still needs when something is missing.
    Time zone and keyboard follow on the next pages of the Region stage.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick
import QtQuick.Controls as Controls

SetupPage {
    id: page
    picture: "globe"
    title: qsTr("Welcome to ChoutesOS")
    subtitle: qsTr("Choose your language. ChoutesOS and this setup use it from now on; the time zone and the keyboard come next.")

    property string filter: ""
    readonly property var languageList: {
        var out = [];
        for (var i = 0; i < languageNames.count; i++) {
            var item = languageNames.itemAt(i);
            if (!item)
                continue;
            if (page.filter === "" || item.label.toLowerCase().indexOf(page.filter) >= 0
                    || item.englishLabel.toLowerCase().indexOf(page.filter) >= 0)
                out.push({ label: item.label, englishLabel: item.englishLabel, index: i });
        }
        return out;
    }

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

    Column {
        anchors.fill: parent
        spacing: 14

        // What the computer still needs (only when something is missing).
        Rectangle {
            width: parent.width
            visible: !config.requirementsModel.satisfiedRequirements
            height: visible ? needs.implicitHeight + 24 : 0
            radius: 6
            color: config.requirementsModel.satisfiedMandatory ? "#3A2E12" : "#3B1720"
            border.width: 1
            border.color: config.requirementsModel.satisfiedMandatory ? "#7A5F22" : "#7D2E3C"
            Column {
                id: needs
                x: 14
                y: 12
                width: parent.width - 28
                spacing: 6
                Text {
                    text: config.requirementsModel.satisfiedMandatory
                          ? qsTr("ChoutesOS can be installed, but some things are not ideal")
                          : qsTr("This computer cannot run ChoutesOS yet")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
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

        Text {
            text: qsTr("Language")
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }

        Rectangle {
            width: parent.width
            height: 36
            radius: 4
            color: "#1C1C26"
            border.width: 1
            border.color: search.activeFocus ? "#8B5CF6" : "#2A2A35"
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: search.text === ""
                text: qsTr("Search for a language")
                color: "#7F7B8E"
                font.family: "Inter"
                font.pixelSize: 13
            }
            TextInput {
                id: search
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                verticalAlignment: TextInput.AlignVCenter
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 13
                selectByMouse: true
                onTextChanged: page.filter = text.trim().toLowerCase()
            }
        }

        Rectangle {
            width: parent.width
            height: parent.height - y
            radius: 6
            color: "#17171F"
            border.width: 1
            border.color: "#22222C"
            clip: true
            ListView {
                id: languages
                anchors.fill: parent
                anchors.margins: 4
                model: page.languageList
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                // Show the chosen language: its place in this (sorted, filtered) list, not its number in Calamares.
                function showChosen() {
                    var list = page.languageList || [];
                    for (var i = 0; i < list.length; i++) {
                        if (list[i].index === config.localeIndex) {
                            languages.positionViewAtIndex(i, ListView.Center);
                            return;
                        }
                    }
                }
                Component.onCompleted: Qt.callLater(showChosen)
                onCountChanged: if (page.filter === "") Qt.callLater(showChosen)
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool chosen: modelData.index === config.localeIndex
                    width: languages.width
                    height: 38
                    radius: 4
                    color: chosen ? "#2B2150" : (rowArea.containsMouse ? "#1C1C26" : "transparent")
                    Rectangle {
                        visible: parent.chosen
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: 3
                        height: 16
                        radius: 2
                        color: "#A78BFA"
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData.label
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: parent.chosen ? Font.DemiBold : Font.Normal
                    }
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        visible: parent.modelData.englishLabel !== parent.modelData.label
                        text: parent.modelData.englishLabel
                        color: "#8A8AA0"
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                    MouseArea {
                        id: rowArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: config.localeIndex = parent.modelData.index
                    }
                }
            }
        }
    }
}
