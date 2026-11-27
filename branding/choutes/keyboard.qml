/*
    Choutes Project installer: Keyboard (module keyboardq). The layout and its variant, a field
    to try them, and the keyboard model. The same look as the other pages of the installer.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: page
    color: "#15131F"

    property string layoutFilter: ""
    // The layouts that match the search: {label, index}.
    readonly property var layoutList: {
        var out = [];
        if (page.layoutFilter === "")
            return out;
        for (var i = 0; i < layoutNames.count; i++) {
            var item = layoutNames.itemAt(i);
            if (item && (item.label.toLowerCase().indexOf(page.layoutFilter) >= 0
                         || item.key.toLowerCase().indexOf(page.layoutFilter) >= 0))
                out.push({ label: item.label, index: i });
        }
        return out;
    }
    Item {
        visible: false
        Repeater {
            id: layoutNames
            model: config.keyboardLayoutsModel
            delegate: Item {
                required property string label
                required property string key
            }
        }
    }
    property bool modelsOpen: false

    Component.onCompleted: {
        layouts.positionViewAtIndex(config.keyboardLayoutsModel.currentIndex, ListView.Center);
        variants.positionViewAtIndex(config.keyboardVariantsModel.currentIndex, ListView.Center);
    }

    // The names of the keyboard models (to show the chosen one).
    Item {
        visible: false
        Repeater {
            id: modelNames
            model: config.keyboardModelsModel
            delegate: Item { required property string label }
        }
    }
    readonly property string currentModel: {
        var item = modelNames.count > 0 ? modelNames.itemAt(config.keyboardModelsModel.currentIndex) : null;
        return item ? item.label : "";
    }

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
            if (kind === "keyboard") {
                c.beginPath(); c.roundedRect(2.5, 5.5, 19, 13, 2.5, 2.5); c.stroke();
                c.lineWidth = 2.4;
                c.beginPath();
                for (var i = 0; i < 4; i++) { c.moveTo(6.5 + i * 3.7, 9.5); c.lineTo(6.6 + i * 3.7, 9.5); }
                c.moveTo(6.5, 12.3); c.lineTo(6.6, 12.3); c.moveTo(17.6, 12.3); c.lineTo(17.7, 12.3);
                c.stroke();
                c.lineWidth = 2;
                c.beginPath(); c.moveTo(8, 15.3); c.lineTo(16, 15.3); c.stroke();
            } else if (kind === "type") {
                c.beginPath(); c.moveTo(5, 7); c.lineTo(5, 5); c.lineTo(19, 5); c.lineTo(19, 7); c.stroke();
                c.beginPath(); c.moveTo(12, 5); c.lineTo(12, 19); c.moveTo(9, 19); c.lineTo(15, 19); c.stroke();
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

    component ListRow: Rectangle {
        id: row
        property string caption
        property bool chosen: false
        signal picked()
        height: 38
        radius: 9
        color: chosen ? "#2A1F4A" : (rowArea.containsMouse ? "#1E1A2C" : "transparent")
        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 48
            text: row.caption
            color: row.chosen ? "#FFFFFF" : "#DCD8EA"
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: row.chosen ? Font.DemiBold : Font.Normal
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
            visible: row.chosen
        }
        MouseArea {
            id: rowArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: row.picked()
        }
    }

    component ColumnTitle: Text {
        color: "#8C86A3"
        font.family: "Inter"
        font.pixelSize: 12
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.8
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
                    text: qsTr("Keyboard")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: qsTr("Choose how your keyboard types. Try it in the field below before you go on.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            // Layout and variant.
            Rectangle {
                width: parent.width
                height: 340
                radius: 16
                color: "#1A1726"
                border.width: 1
                border.color: "#2E2843"

                Item {
                    id: layoutColumn
                    x: 12
                    y: 12
                    width: (parent.width - 24) * 0.55
                    height: parent.height - 24
                    ColumnTitle {
                        id: layoutTitle
                        x: 6
                        height: 24
                        verticalAlignment: Text.AlignVCenter
                        text: qsTr("Layout")
                    }
                    Rectangle {
                        id: layoutSearch
                        anchors.top: layoutTitle.bottom
                        anchors.topMargin: 6
                        width: parent.width - 8
                        height: 38
                        radius: 10
                        color: "#15131F"
                        border.width: 1
                        border.color: layoutInput.activeFocus ? "#7C46F3" : "#2E2843"
                        LineIcon {
                            id: layoutSearchIcon
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 18
                            height: 18
                            kind: "search"
                            tint: "#8C86A3"
                        }
                        TextInput {
                            id: layoutInput
                            anchors.left: layoutSearchIcon.right
                            anchors.leftMargin: 8
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: "#FFFFFF"
                            selectionColor: "#5B18E5"
                            font.family: "Inter"
                            font.pixelSize: 13
                            clip: true
                            onTextChanged: page.layoutFilter = text.trim().toLowerCase()
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: layoutInput.text === ""
                                text: qsTr("Search for a layout")
                                color: "#6E6A80"
                                font: layoutInput.font
                            }
                        }
                    }
                    ListView {
                        id: layouts
                        anchors.top: layoutSearch.bottom
                        anchors.topMargin: 8
                        anchors.bottom: parent.bottom
                        width: parent.width
                        clip: true
                        spacing: 2
                        model: page.layoutFilter === "" ? config.keyboardLayoutsModel : page.layoutList
                        boundsBehavior: Flickable.StopAtBounds
                        Controls.ScrollBar.vertical: Controls.ScrollBar { }
                        // Without a search: the model itself; with a search: the plain list of
                        // the layouts that match (rows that are only hidden confuse the scrolling).
                        delegate: ListRow {
                            required property int index
                            required property var model
                            readonly property int layoutIndex: page.layoutFilter === "" ? index : model.modelData.index
                            width: layouts.width - 22   // room for the scroll bar
                            caption: page.layoutFilter === "" ? model.label : model.modelData.label
                            chosen: layoutIndex === config.keyboardLayoutsModel.currentIndex
                            onPicked: config.keyboardLayoutsModel.currentIndex = layoutIndex
                        }
                    }
                }
                Rectangle {
                    x: layoutColumn.x + layoutColumn.width + 6
                    y: 12
                    width: 1
                    height: parent.height - 24
                    color: "#2E2843"
                }
                Item {
                    x: layoutColumn.x + layoutColumn.width + 18
                    y: 12
                    width: parent.width - x - 12
                    height: parent.height - 24
                    ColumnTitle {
                        id: variantTitle
                        x: 6
                        height: 24
                        verticalAlignment: Text.AlignVCenter
                        text: qsTr("Variant")
                    }
                    ListView {
                        id: variants
                        anchors.top: variantTitle.bottom
                        anchors.topMargin: 6
                        anchors.bottom: parent.bottom
                        width: parent.width
                        clip: true
                        spacing: 2
                        model: config.keyboardVariantsModel
                        boundsBehavior: Flickable.StopAtBounds
                        Controls.ScrollBar.vertical: Controls.ScrollBar { }
                        delegate: ListRow {
                            required property int index
                            required property string label
                            caption: label
                            width: variants.width - 22   // room for the scroll bar
                            chosen: index === config.keyboardVariantsModel.currentIndex
                            onPicked: config.keyboardVariantsModel.currentIndex = index
                        }
                    }
                }
            }

            // Try it.
            Rectangle {
                width: parent.width
                height: 64
                radius: 16
                color: "#1A1726"
                border.width: tryInput.activeFocus ? 2 : 1
                border.color: tryInput.activeFocus ? "#7C46F3" : "#2E2843"
                LineIcon {
                    id: tryIcon
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "type"
                }
                TextInput {
                    id: tryInput
                    anchors.left: tryIcon.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#FFFFFF"
                    selectionColor: "#5B18E5"
                    font.family: "Inter"
                    font.pixelSize: 15
                    clip: true
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: tryInput.text === ""
                        text: qsTr("Type here to try your keyboard")
                        color: "#6E6A80"
                        font: tryInput.font
                    }
                }
            }

            // Keyboard model (rarely changed: closed until it is opened).
            Rectangle {
                width: parent.width
                height: modelHeader.height + (page.modelsOpen ? modelList.height + 1 : 0)
                radius: 16
                color: "#1A1726"
                border.width: page.modelsOpen ? 2 : 1
                border.color: page.modelsOpen ? "#7C46F3" : "#2E2843"
                clip: true
                Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Item {
                    id: modelHeader
                    width: parent.width
                    height: 72
                    Rectangle {
                        id: modelIcon
                        x: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 40
                        radius: 12
                        color: "#262236"
                        LineIcon {
                            anchors.centerIn: parent
                            kind: "keyboard"
                        }
                    }
                    Column {
                        anchors.left: modelIcon.right
                        anchors.leftMargin: 14
                        anchors.right: modelChevron.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            text: qsTr("Keyboard model")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: page.currentModel
                            color: "#B4AFC8"
                            font.family: "Inter"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    LineIcon {
                        id: modelChevron
                        anchors.right: parent.right
                        anchors.rightMargin: 20
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "chevron"
                        tint: "#B4AFC8"
                        rotation: page.modelsOpen ? 180 : 0
                        Behavior on rotation { NumberAnimation { duration: 180 } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            page.modelsOpen = !page.modelsOpen;
                            if (page.modelsOpen)
                                modelView.positionViewAtIndex(config.keyboardModelsModel.currentIndex, ListView.Center);
                        }
                    }
                }
                Column {
                    id: modelList
                    anchors.top: modelHeader.bottom
                    width: parent.width
                    Rectangle { width: parent.width; height: 1; color: "#2E2843" }
                    ListView {
                        id: modelView
                        x: 8
                        width: parent.width - 16
                        height: 220
                        clip: true
                        spacing: 2
                        model: config.keyboardModelsModel
                        boundsBehavior: Flickable.StopAtBounds
                        // A slim scroll bar of its own, inside the list (pack 204).
                        Controls.ScrollBar.vertical: Controls.ScrollBar {
                            policy: Controls.ScrollBar.AsNeeded
                            contentItem: Rectangle {
                                implicitWidth: 6
                                radius: 3
                                color: "#4A4363"
                            }
                            background: Item { }
                        }
                        delegate: ListRow {
                            required property int index
                            required property string label
                            caption: label
                            width: modelView.width - 24   // room for the scroll bar (slim, pack 204)
                            chosen: index === config.keyboardModelsModel.currentIndex
                            onPicked: {
                                config.keyboardModelsModel.currentIndex = index;
                                page.modelsOpen = false;
                            }
                        }
                    }
                    Item { width: 1; height: 8 }
                }
            }

            Text {
                width: parent.width
                visible: text !== ""
                text: config.prettyStatus
                color: "#8C86A3"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                textFormat: Text.StyledText
            }
        }
    }
}
