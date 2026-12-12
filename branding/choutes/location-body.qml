/*
    Pack 321: shown inside the ChoutesOS Setup card (location.qml, SetupPage.qml); the look in the ChoutesOS 27 design.
    ChoutesOS installer: Location (module localeq). The time zone (a region, then a city),
    the language of the system, and the formats of dates and numbers. The same look as the other
    pages of the installer. Nothing is looked up online: the time zone is chosen here.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: page
    color: "transparent"

    readonly property string currentRegion: config.currentLocation ? config.currentLocation.region : ""
    readonly property string currentZone: config.currentLocation ? config.currentLocation.zone : ""
    property string shownRegion: currentRegion
    property string cityFilter: ""
    // "language" or "formats": the list that is open (over the page).
    property string openList: ""
    property string localeFilter: ""

    // "de_DE.UTF-8 UTF-8" and "de_DE.UTF-8" -> "de_DE".
    function shortLocale(code) {
        return String(code).split(" ")[0].replace(/\.UTF-8$/i, "").replace(/\.utf8$/i, "");
    }
    // The lists show only what matches the search: they are built here as plain lists (rows
    // that are only hidden confuse the scrolling of a list).
    readonly property var localeList: {
        if (page.openList === "")
            return [];
        var all = config.supportedLocales, out = [];
        for (var i = 0; i < all.length; i++)
            if (page.localeFilter === "" || String(all[i]).toLowerCase().indexOf(page.localeFilter) >= 0)
                out.push(all[i]);
        return out;
    }
    property var cityList: []
    function buildCities() {
        var out = [];
        for (var i = 0; i < cityNames.count; i++) {
            var item = cityNames.itemAt(i);
            if (item && (page.cityFilter === "" || item.name.toLowerCase().indexOf(page.cityFilter) >= 0))
                out.push({ name: item.name, key: item.key });
        }
        page.cityList = out;
    }
    onCityFilterChanged: buildCities()

    function openPicker(which) {
        page.localeFilter = "";
        pickerSearch.text = "";
        page.openList = which;
        pickerSearch.forceActiveFocus();
        // Show the chosen one in the middle of the list.
        var current = page.shortLocale(which === "language" ? config.currentLanguageCode : config.currentLCCode);
        var all = page.localeList;
        for (var i = 0; i < all.length; i++) {
            if (page.shortLocale(all[i]) === current) {
                var index = i;
                Qt.callLater(function() { pickerList.positionViewAtIndex(index, ListView.Center); });
                break;
            }
        }
    }

    // The cities of the chosen region (read from the model, for the list above).
    Item {
        visible: false
        Repeater {
            id: cityNames
            model: config.regionalZonesModel
            delegate: Item {
                required property string name
                required property string key
            }
            onItemAdded: Qt.callLater(page.buildCities)
            onItemRemoved: Qt.callLater(page.buildCities)
        }
    }

    Component.onCompleted: {
        if (page.currentRegion !== "")
            config.regionalZonesModel.region = page.currentRegion;
    }

    component LineIcon: Canvas {
        id: icon
        property string kind
        property color tint: "#B79CFF"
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
            if (kind === "clock") {
                c.beginPath(); c.arc(12, 12, 9, 0, Math.PI * 2); c.stroke();
                c.beginPath(); c.moveTo(12, 7); c.lineTo(12, 12); c.lineTo(15.5, 14); c.stroke();
            } else if (kind === "pin") {
                c.beginPath(); c.moveTo(12, 21.5);
                c.bezierCurveTo(12, 21.5, 19, 15, 19, 9.5); c.bezierCurveTo(19, 5.5, 15.9, 2.5, 12, 2.5);
                c.bezierCurveTo(8.1, 2.5, 5, 5.5, 5, 9.5); c.bezierCurveTo(5, 15, 12, 21.5, 12, 21.5);
                c.closePath(); c.stroke();
                c.beginPath(); c.arc(12, 9.5, 2.6, 0, Math.PI * 2); c.stroke();
            } else if (kind === "language") {
                c.beginPath(); c.moveTo(3, 5.5); c.lineTo(13, 5.5); c.moveTo(8, 3); c.lineTo(8, 5.5); c.stroke();
                c.beginPath(); c.moveTo(11, 5.5); c.bezierCurveTo(10, 10, 7, 13, 3.5, 14.5); c.stroke();
                c.beginPath(); c.moveTo(5.5, 9); c.bezierCurveTo(7, 11.5, 9, 13, 11.5, 14); c.stroke();
                c.beginPath(); c.moveTo(12.5, 21); c.lineTo(16.5, 11); c.lineTo(20.5, 21); c.moveTo(14, 17.5); c.lineTo(19, 17.5); c.stroke();
            } else if (kind === "calendar") {
                c.beginPath(); c.roundedRect(3.5, 5, 17, 15.5, 2.5, 2.5); c.stroke();
                c.beginPath(); c.moveTo(3.5, 10); c.lineTo(20.5, 10); c.moveTo(8, 3); c.lineTo(8, 6.5); c.moveTo(16, 3); c.lineTo(16, 6.5); c.stroke();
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

    // A search field in the style of the installer.
    component SearchField: Rectangle {
        id: field
        property alias text: input.text
        property string placeholder
        height: 38
        radius: 12
        color: "#17171F"
        border.width: 1
        border.color: input.activeFocus ? "#8B5CF6" : "#2A2A35"
        LineIcon {
            id: fieldIcon
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            kind: "search"
            tint: "#8A8AA0"
        }
        TextInput {
            id: input
            anchors.left: fieldIcon.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            color: "#FFFFFF"
            selectionColor: "#7C3AED"
            font.family: "Inter"
            font.pixelSize: 13
            clip: true
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text === ""
                text: field.placeholder
                color: "#6A6A7C"
                font: input.font
            }
        }
    }

    // A row of a list: the name, and a tick when chosen.
    component ListRow: Rectangle {
        id: row
        property string caption
        property bool chosen: false
        signal picked()
        height: 38
        radius: 9
        color: chosen ? "#1B1530" : (rowArea.containsMouse ? "#17122A" : "transparent")
        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 48
            text: row.caption
            color: row.chosen ? "#FFFFFF" : "#DCDCE6"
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
            tint: "#8B5CF6"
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

    // Language or formats: the current choice; a click opens the list (the picker below).
    component LocaleChoice: Rectangle {
        id: choice
        property string kind
        property string title
        property string status
        signal clicked()
        height: 72
        radius: 12
        color: choiceArea.containsMouse ? "#17122A" : "#17171F"
        border.width: 1
        border.color: choiceArea.containsMouse ? "#3A2D63" : "#2A2A35"
        Behavior on color { ColorAnimation { duration: 120 } }
        Rectangle {
            id: choiceIcon
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 40
            radius: 12
            color: "#22222C"
            LineIcon {
                anchors.centerIn: parent
                kind: choice.kind
            }
        }
        Column {
            anchors.left: choiceIcon.right
            anchors.leftMargin: 14
            anchors.right: choiceButton.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Text {
                text: choice.title
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: choice.status
                color: "#A2A2B3"
                font.family: "Inter"
                font.pixelSize: 12
                textFormat: Text.StyledText
                elide: Text.ElideRight
            }
        }
        Rectangle {
            id: choiceButton
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            width: changeText.implicitWidth + 28
            height: 32
            radius: 12
            color: "transparent"
            border.width: 1
            border.color: "#33333F"
            Text {
                id: changeText
                anchors.centerIn: parent
                text: qsTr("Change")
                color: "#F3F3F7"
                font.family: "Inter"
                font.pixelSize: 13
            }
        }
        MouseArea {
            id: choiceArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: choice.clicked()
        }
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: content.height + 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            y: 0
            x: 0
            width: flick.width - 14
            spacing: 16

            // Title and the chosen time zone.
            Item {
                width: parent.width
                height: Math.max(titleColumn.height, zonePill.height)
                Column {
                    id: titleColumn
                    anchors.left: parent.left
                    anchors.right: zonePill.left
                    anchors.rightMargin: 16
                    spacing: 6
                    Text {
                        visible: false     // the title is in the frame of the page (pack 327)
                        width: parent.width
                        text: qsTr("Location")
                        color: "#FFFFFF"
                        font.family: "Poppins"
                        font.pixelSize: 24
                        font.weight: Font.DemiBold
                    }
                    Text {
                        visible: false     // the title is in the frame of the page (pack 327)
                        width: parent.width
                        text: qsTr("Where are you? This sets the clock, the language of the system, and how dates and numbers are written.")
                        color: "#A2A2B3"
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
                Rectangle {
                    id: zonePill
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: 2
                    width: zoneRow.implicitWidth + 28
                    height: 32
                    radius: 12
                    color: "#221839"
                    border.width: 1
                    border.color: "#3A2D63"
                    Row {
                        id: zoneRow
                        anchors.centerIn: parent
                        spacing: 6
                        LineIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            height: 16
                            kind: "clock"
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: config.currentTimezoneName
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            // Time zone: a region on the left, its cities on the right.
            Rectangle {
                width: parent.width
                height: 360
                radius: 12
                color: "#121219"
                border.width: 1
                border.color: "#1F1F2A"

                Item {
                    id: regionsColumn
                    x: 12
                    y: 12
                    width: (parent.width - 24) * 0.38
                    height: parent.height - 24
                    Row {
                        id: regionsHeader
                        x: 6
                        height: 32
                        spacing: 8
                        LineIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 18
                            height: 18
                            kind: "pin"
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Region")
                            color: "#8A8AA0"
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            font.capitalization: Font.AllUppercase
                            font.letterSpacing: 0.8
                        }
                    }
                    ListView {
                        id: regions
                        anchors.top: regionsHeader.bottom
                        anchors.topMargin: 6
                        width: parent.width
                        anchors.bottom: parent.bottom
                        clip: true
                        spacing: 2
                        model: config.regionModel
                        boundsBehavior: Flickable.StopAtBounds
                        Controls.ScrollBar.vertical: Controls.ScrollBar { }
                        delegate: ListRow {
                            required property string name
                            required property string key
                            width: regions.width - 22   // room for the scroll bar
                            caption: name
                            chosen: key === page.shownRegion
                            onPicked: {
                                page.shownRegion = key;
                                page.cityFilter = "";
                                citySearch.text = "";
                                cities.positionViewAtBeginning();
                                config.regionalZonesModel.region = key;
                            }
                        }
                    }
                }
                Rectangle {
                    x: regionsColumn.x + regionsColumn.width + 6
                    y: 12
                    width: 1
                    height: parent.height - 24
                    color: "#2A2A35"
                }
                Item {
                    x: regionsColumn.x + regionsColumn.width + 18
                    y: 12
                    width: parent.width - x - 12
                    height: parent.height - 24
                    SearchField {
                        id: citySearch
                        width: parent.width
                        placeholder: qsTr("Search for a city")
                        onTextChanged: page.cityFilter = text.trim().toLowerCase()
                    }
                    Text {
                        anchors.centerIn: cities
                        visible: page.cityList.length === 0 && page.cityFilter !== ""
                        text: qsTr("No city found")
                        color: "#8A8AA0"
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                    ListView {
                        id: cities
                        anchors.top: citySearch.bottom
                        anchors.topMargin: 8
                        anchors.bottom: parent.bottom
                        width: parent.width
                        clip: true
                        spacing: 2
                        model: page.cityList
                        boundsBehavior: Flickable.StopAtBounds
                        Controls.ScrollBar.vertical: Controls.ScrollBar { }
                        delegate: ListRow {
                            required property var modelData
                            width: cities.width - 22   // room for the scroll bar
                            caption: modelData.name
                            chosen: modelData.key === page.currentZone && page.shownRegion === page.currentRegion
                            onPicked: config.setCurrentLocation(page.shownRegion, modelData.key)
                        }
                    }
                }
            }

            LocaleChoice {
                width: parent.width
                kind: "language"
                title: qsTr("Language of the system")
                status: config.currentLanguageStatus
                onClicked: page.openPicker("language")
            }
            LocaleChoice {
                width: parent.width
                kind: "calendar"
                title: qsTr("Dates, times, and numbers")
                status: config.currentLCStatus
                onClicked: page.openPicker("formats")
            }
        }
    }

    // The list of languages or formats, over the page.
    Rectangle {
        id: picker
        anchors.fill: parent
        visible: page.openList !== ""
        color: Qt.rgba(0.04, 0.03, 0.08, 0.72)
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        MouseArea {
            anchors.fill: parent
            onClicked: page.openList = ""
            onWheel: (wheel) => wheel.accepted = true
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 560)
            height: Math.min(parent.height - 80, 560)
            radius: 12
            color: "#17171F"
            border.width: 1
            border.color: "#3A2D63"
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
                        text: page.openList === "language" ? qsTr("Language of the system") : qsTr("Dates, times, and numbers")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: doneText.implicitWidth + 28
                        height: 30
                        radius: 12
                        color: doneArea.containsMouse ? "#1C1C26" : "transparent"
                        border.width: 1
                        border.color: "#33333F"
                        Text {
                            id: doneText
                            anchors.centerIn: parent
                            text: qsTr("Close")
                            color: "#F3F3F7"
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                        MouseArea {
                            id: doneArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.openList = ""
                        }
                    }
                }
                SearchField {
                    id: pickerSearch
                    width: parent.width
                    placeholder: qsTr("Search, for example “en_GB” or “ms_MY”")
                    onTextChanged: page.localeFilter = text.trim().toLowerCase()
                }
            }
            Text {
                anchors.centerIn: pickerList
                visible: page.localeList.length === 0 && page.openList !== ""
                text: qsTr("Nothing found")
                color: "#8A8AA0"
                font.family: "Inter"
                font.pixelSize: 13
            }
            ListView {
                id: pickerList
                anchors.top: pickerHead.bottom
                anchors.topMargin: 10
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                x: 12
                width: parent.width - 24
                clip: true
                spacing: 2
                model: page.localeList
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                delegate: ListRow {
                    required property string modelData
                    // Room for the scroll bar: the check mark of the chosen row stays visible.
                    width: pickerList.width - 22
                    caption: page.shortLocale(modelData)
                    chosen: page.shortLocale(modelData) === page.shortLocale(page.openList === "language" ? config.currentLanguageCode : config.currentLCCode)
                    onPicked: {
                        if (page.openList === "language")
                            config.currentLanguageCode = modelData;
                        else
                            config.currentLCCode = modelData;
                        page.openList = "";
                    }
                }
            }
        }
    }
}
