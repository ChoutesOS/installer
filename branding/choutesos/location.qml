/*
    Choutes Project installer: Location (module localeq). The time zone (a region, then a city),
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
    color: "#15131F"

    readonly property string currentRegion: config.currentLocation ? config.currentLocation.region : ""
    readonly property string currentZone: config.currentLocation ? config.currentLocation.zone : ""
    property string shownRegion: currentRegion
    property string cityFilter: ""
    // "language" or "formats": the list that is open.
    property string openList: ""

    Component.onCompleted: {
        if (page.currentRegion !== "")
            config.regionalZonesModel.region = page.currentRegion;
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
        radius: 10
        color: "#15131F"
        border.width: 1
        border.color: input.activeFocus ? "#7C46F3" : "#2E2843"
        LineIcon {
            id: fieldIcon
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            kind: "search"
            tint: "#8C86A3"
        }
        TextInput {
            id: input
            anchors.left: fieldIcon.right
            anchors.leftMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            color: "#FFFFFF"
            selectionColor: "#5B18E5"
            font.family: "Inter"
            font.pixelSize: 13
            clip: true
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: input.text === ""
                text: field.placeholder
                color: "#6E6A80"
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

    // Language or formats: the current choice, and the list when it is open. (An inline
    // component cannot use the ids of this file, so everything comes in as properties.)
    component LocaleChoice: Rectangle {
        id: choice
        property string kind
        property string title
        property string status
        property string current
        property var locales: []
        property bool open: false
        property string filter: ""
        signal toggled()
        signal picked(string code)
        function shortLocale(code) {
            return String(code).split(" ")[0].replace(".UTF-8", "");
        }
        onOpenChanged: {
            choice.filter = "";
            localeSearch.text = "";
        }
        height: choiceHeader.height + (open ? choiceList.height + 1 : 0)
        radius: 16
        color: "#1A1726"
        border.width: open ? 2 : 1
        border.color: open ? "#7C46F3" : "#2E2843"
        clip: true
        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

        Item {
            id: choiceHeader
            width: parent.width
            height: 72
            Rectangle {
                id: choiceIcon
                x: 18
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                radius: 12
                color: "#262236"
                LineIcon {
                    anchors.centerIn: parent
                    kind: choice.kind
                }
            }
            Column {
                anchors.left: choiceIcon.right
                anchors.leftMargin: 14
                anchors.right: choiceChevron.left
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
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 12
                    textFormat: Text.StyledText
                    elide: Text.ElideRight
                }
            }
            LineIcon {
                id: choiceChevron
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                kind: "chevron"
                tint: "#B4AFC8"
                rotation: choice.open ? 180 : 0
                Behavior on rotation { NumberAnimation { duration: 180 } }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: choice.toggled()
            }
        }
        Column {
            id: choiceList
            anchors.top: choiceHeader.bottom
            width: parent.width
            Rectangle { width: parent.width; height: 1; color: "#2E2843" }
            Item { width: 1; height: 10 }
            SearchField {
                id: localeSearch
                x: 12
                width: parent.width - 24
                placeholder: qsTr("Search, for example “en_GB” or “ms_MY”")
                onTextChanged: choice.filter = text.trim().toLowerCase()
            }
            Item { width: 1; height: 6 }
            ListView {
                id: localeView
                x: 8
                width: parent.width - 16
                height: 220
                clip: true
                model: choice.open ? choice.locales : []
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                delegate: ListRow {
                    required property string modelData
                    readonly property bool matches: choice.filter === "" || modelData.toLowerCase().indexOf(choice.filter) >= 0
                    width: localeView.width
                    height: matches ? 38 : 0
                    visible: matches
                    caption: choice.shortLocale(modelData)
                    chosen: modelData === choice.current
                    onPicked: choice.picked(modelData)
                }
            }
            Item { width: 1; height: 8 }
        }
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
                        width: parent.width
                        text: qsTr("Location")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 24
                        font.weight: Font.DemiBold
                    }
                    Text {
                        width: parent.width
                        text: qsTr("Where are you? This sets the clock, the language of the system, and how dates and numbers are written.")
                        color: "#B4AFC8"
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
                    radius: 16
                    color: "#221839"
                    border.width: 1
                    border.color: "#4A3A7A"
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
                radius: 16
                color: "#1A1726"
                border.width: 1
                border.color: "#2E2843"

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
                            color: "#8C86A3"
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
                            width: regions.width - 8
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
                    color: "#2E2843"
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
                    ListView {
                        id: cities
                        anchors.top: citySearch.bottom
                        anchors.topMargin: 8
                        anchors.bottom: parent.bottom
                        width: parent.width
                        clip: true
                        spacing: 2
                        model: config.regionalZonesModel
                        boundsBehavior: Flickable.StopAtBounds
                        Controls.ScrollBar.vertical: Controls.ScrollBar { }
                        delegate: ListRow {
                            required property string name
                            required property string key
                            readonly property bool matches: page.cityFilter === "" || name.toLowerCase().indexOf(page.cityFilter) >= 0
                            width: cities.width - 8
                            height: matches ? 38 : 0
                            visible: matches
                            caption: name
                            chosen: key === page.currentZone && page.shownRegion === page.currentRegion
                            onPicked: config.setCurrentLocation(page.shownRegion, key)
                        }
                    }
                }
            }

            LocaleChoice {
                width: parent.width
                kind: "language"
                title: qsTr("Language of the system")
                status: config.currentLanguageStatus
                current: config.currentLanguageCode
                locales: config.supportedLocales
                open: page.openList === "language"
                onToggled: page.openList = open ? "" : "language"
                onPicked: (code) => {
                    config.currentLanguageCode = code;
                    page.openList = "";
                }
            }
            LocaleChoice {
                width: parent.width
                kind: "calendar"
                title: qsTr("Dates, times, and numbers")
                status: config.currentLCStatus
                current: config.currentLCCode
                locales: config.supportedLocales
                open: page.openList === "formats"
                onToggled: page.openList = open ? "" : "formats"
                onPicked: (code) => {
                    config.currentLCCode = code;
                    page.openList = "";
                }
            }
        }
    }
}
