/*
    ChoutesOS Setup, Language (module welcomeq). The language of ChoutesOS as a searchable list (the name of
    each language in itself and in English), and what this computer still needs when something is missing.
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
    subtitle: qsTr("Choose your language. Setup and ChoutesOS use it from now on.")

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

        Rectangle {
            width: parent.width
            visible: !config.requirementsModel.satisfiedRequirements
            height: visible ? needs.implicitHeight + 28 : 0
            radius: 12
            color: config.requirementsModel.satisfiedMandatory ? "#241C0C" : "#2A1218"
            border.width: 1
            border.color: config.requirementsModel.satisfiedMandatory ? "#5C4718" : "#6A2632"
            Column {
                id: needs
                x: 18
                y: 14
                width: parent.width - 36
                spacing: 6
                Row {
                    spacing: 10
                    Glyph { width: 18; height: 18; kind: "warning"; tint: config.requirementsModel.satisfiedMandatory ? "#FBBF24" : "#F87171" }
                    Text {
                        text: config.requirementsModel.satisfiedMandatory
                              ? qsTr("ChoutesOS can be installed, but some things are not ideal")
                              : qsTr("This computer cannot run ChoutesOS yet")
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
                        leftPadding: 28
                        text: "• " + negatedText + (details !== "" ? "  " + details : "")
                        color: mandatory ? "#FFC2CB" : "#F2DFB5"
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        Rectangle {
            id: box
            width: parent.width
            height: parent.height - y
            radius: 16
            color: "#121219"
            border.width: 1
            border.color: "#1F1F2A"
            clip: true

            Rectangle {
                id: searchBox
                x: 16
                y: 16
                width: parent.width - 32
                height: 44
                radius: 12
                color: "#17171F"
                border.width: 1
                border.color: search.activeFocus ? "#8B5CF6" : "#2A2A36"
                Glyph {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    kind: "globe"
                    tint: "#8A8AA0"
                }
                Text {
                    x: 44
                    anchors.verticalCenter: parent.verticalCenter
                    visible: search.text === ""
                    text: qsTr("Search for a language")
                    color: "#7D7D92"
                    font.family: "Inter"
                    font.pixelSize: 14
                }
                TextInput {
                    id: search
                    anchors.fill: parent
                    anchors.leftMargin: 44
                    anchors.rightMargin: 14
                    verticalAlignment: TextInput.AlignVCenter
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 14
                    selectByMouse: true
                    clip: true
                    onTextChanged: page.filter = text.trim().toLowerCase()
                }
            }

            ListView {
                id: languages
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: searchBox.bottom
                anchors.bottom: parent.bottom
                anchors.margins: 10
                anchors.topMargin: 10
                clip: true
                spacing: 2
                model: page.languageList
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: Controls.ScrollBar { policy: Controls.ScrollBar.AsNeeded }

                function showChosen() {
                    var list = page.languageList;
                    for (var i = 0; i < list.length; i++) {
                        if (list[i].index === config.localeIndex) {
                            languages.positionViewAtIndex(i, ListView.Center);
                            return;
                        }
                    }
                }
                Component.onCompleted: Qt.callLater(showChosen)

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool chosen: modelData.index === config.localeIndex
                    width: languages.width - 18
                    height: 44
                    radius: 10
                    color: chosen ? "#241A40" : (area.containsMouse ? "#1A1A24" : "transparent")
                    border.width: chosen ? 1 : 0
                    border.color: "#5B3DF5"
                    Rectangle {
                        id: mark
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20
                        radius: 10
                        color: parent.chosen ? "#8B5CF6" : "transparent"
                        border.width: parent.chosen ? 0 : 2
                        border.color: "#3A3A48"
                        Glyph { anchors.centerIn: parent; width: 12; height: 12; visible: parent.parent.chosen; kind: "check"; stroke: 3; tint: "#FFFFFF" }
                    }
                    Text {
                        anchors.left: mark.right
                        anchors.leftMargin: 14
                        anchors.right: english.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData.label
                        horizontalAlignment: Text.AlignLeft     // names in Arabic, Persian or Hebrew start on the left too
                        color: "#F3F3F7"
                        font.family: "Inter"
                        font.pixelSize: 14
                        font.weight: parent.chosen ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    Text {
                        id: english
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        visible: parent.modelData.englishLabel !== parent.modelData.label
                        text: parent.modelData.englishLabel
                        color: "#8A8AA0"
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: area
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
