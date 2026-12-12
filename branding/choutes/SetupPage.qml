/*
    ChoutesOS Setup: the frame of every page (the design of choutes.com). The whole window is the page: the
    violet and blue light of choutes.com with its faint grid, and one column in the middle with the page
    picture, the title, one line that says what the page is for, and the page itself under it. No empty
    side panel.
      SetupPage { picture: "wifi"; title: "..."; subtitle: "..."; <content items> }
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: page
    color: "#0B0B10"
    property string picture: "globe"
    property string title: ""
    property string subtitle: ""
    property Component leftContent: null       // kept for pages of older versions; not shown any more
    property real leftShare: 0
    property int columnWidth: 1000
    default property alias content: body.data

    readonly property color accent: "#8B5CF6"
    readonly property color textMain: "#F3F3F7"
    readonly property color textSoft: "#A2A2B3"
    readonly property color textDim: "#8A8AA0"
    readonly property color surface: "#121219"
    readonly property color surface2: "#17171F"
    readonly property color line: "#1F1F2A"
    readonly property real frameWidth: column.width
    readonly property real frameX: column.x

    Canvas {
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            var g = c.createRadialGradient(width * 0.5, -height * 0.18, 0, width * 0.5, -height * 0.18, width * 0.5);
            g.addColorStop(0, "rgba(124, 58, 237, 0.26)");
            g.addColorStop(1, "rgba(124, 58, 237, 0)");
            c.fillStyle = g;
            c.fillRect(0, 0, width, height);
            var b = c.createRadialGradient(width * 0.95, height * 0.55, 0, width * 0.95, height * 0.55, width * 0.38);
            b.addColorStop(0, "rgba(59, 76, 230, 0.12)");
            b.addColorStop(1, "rgba(59, 76, 230, 0)");
            c.fillStyle = b;
            c.fillRect(0, 0, width, height);
            c.strokeStyle = "rgba(255, 255, 255, 0.028)";
            c.lineWidth = 1;
            for (var x = 0; x < width; x += 56) { c.beginPath(); c.moveTo(x + 0.5, 0); c.lineTo(x + 0.5, height); c.stroke(); }
            for (var y = 0; y < height; y += 56) { c.beginPath(); c.moveTo(0, y + 0.5); c.lineTo(width, y + 0.5); c.stroke(); }
        }
    }

    Item {
        id: column
        width: Math.min(parent.width - 96, page.columnWidth)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 34
        anchors.bottomMargin: 22

        Rectangle {
            id: tile
            visible: page.title !== ""
            width: 56
            height: 56
            radius: 16
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: "#9D74F8" }
                GradientStop { position: 1.0; color: "#5B3DF5" }
            }
            Glyph {
                anchors.centerIn: parent
                width: 28
                height: 28
                kind: page.picture
                tint: "#FFFFFF"
            }
        }
        Text {
            id: titleText
            anchors.left: tile.right
            anchors.leftMargin: 18
            anchors.right: parent.right
            anchors.top: tile.top
            anchors.topMargin: -2
            text: page.title
            visible: text !== ""
            color: page.textMain
            font.family: "Poppins"
            font.pixelSize: 28
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Text {
            id: subtitleText
            anchors.left: titleText.left
            anchors.right: parent.right
            anchors.top: titleText.bottom
            anchors.topMargin: 2
            text: page.subtitle
            visible: text !== ""
            color: page.textSoft
            font.family: "Inter"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        Item {
            id: body
            anchors.top: page.title === "" ? parent.top : (subtitleText.visible && subtitleText.y + subtitleText.height > tile.height ? subtitleText.bottom : tile.bottom)
            anchors.topMargin: page.title === "" ? 0 : 26
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
        }
    }
}
