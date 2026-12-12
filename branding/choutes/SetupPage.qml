/*
    ChoutesOS Setup: the frame of a page (pack 321, in the ChoutesOS 27 design). A large rounded
    card in the middle of the window: a darker panel on the left with a picture (an outline drawing or the
    product screenshot of the slideshow) and the page itself on the right.
      SetupPage { picture: "checklist"; title: "..."; subtitle: "..."; <content items> }
    Pictures: globe, wifi, disk, user, shield, desktop, checklist, check (drawn as vectors, no files).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: page
    color: "#08080C"

    property string picture: "globe"
    property string title: ""
    property string subtitle: ""
    property Component leftContent: null       // replaces the drawing (the slideshow uses it)
    property real leftShare: 0.36
    default property alias content: body.data

    readonly property color accent: "#8B5CF6"
    readonly property color textMain: "#FFFFFF"
    readonly property color textSoft: "#A2A2B3"
    readonly property color textDim: "#8A8AA0"
    readonly property color surface: "#17171F"
    readonly property color line: "#22222C"

    // The light of choutes.com: violet above, blue on the right, a faint grid.
    Canvas {
        id: glow
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            var g = c.createRadialGradient(width * 0.42, -height * 0.05, 0, width * 0.42, -height * 0.05, width * 0.55);
            g.addColorStop(0, "rgba(124, 58, 237, 0.30)");
            g.addColorStop(1, "rgba(124, 58, 237, 0)");
            c.fillStyle = g;
            c.fillRect(0, 0, width, height);
            var b = c.createRadialGradient(width * 0.92, height * 0.35, 0, width * 0.92, height * 0.35, width * 0.4);
            b.addColorStop(0, "rgba(59, 76, 230, 0.18)");
            b.addColorStop(1, "rgba(59, 76, 230, 0)");
            c.fillStyle = b;
            c.fillRect(0, 0, width, height);
            c.strokeStyle = "rgba(255, 255, 255, 0.035)";
            c.lineWidth = 1;
            for (var x = 0; x < width; x += 64) { c.beginPath(); c.moveTo(x + 0.5, 0); c.lineTo(x + 0.5, height); c.stroke(); }
            for (var y = 0; y < height; y += 64) { c.beginPath(); c.moveTo(0, y + 0.5); c.lineTo(width, y + 0.5); c.stroke(); }
        }
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(parent.width - 64, 1240)
        height: Math.min(parent.height - 32, 800)
        radius: 20
        color: "#121219"
        border.width: 1
        border.color: "#22222C"
        clip: true

        Rectangle {
            id: left
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.round(parent.width * page.leftShare)
            radius: 20
            color: "#0D0D13"
            Rectangle {            // square right edge
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 20
                color: parent.color
            }
            Loader {
                anchors.fill: parent
                sourceComponent: page.leftContent !== null ? page.leftContent : drawing
            }
        }

        Item {
            anchors.left: left.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 44
            anchors.rightMargin: 44
            anchors.topMargin: 40
            anchors.bottomMargin: 28

            Text {
                id: titleText
                width: parent.width
                text: page.title
                visible: text !== ""
                color: page.textMain
                font.family: "Poppins"
                font.pixelSize: 30
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                id: subtitleText
                anchors.top: titleText.bottom
                anchors.topMargin: 8
                width: parent.width
                text: page.subtitle
                visible: text !== ""
                color: page.textSoft
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                lineHeight: 1.25
            }
            Item {
                id: body
                anchors.top: page.title === "" ? parent.top : (page.subtitle === "" ? titleText.bottom : subtitleText.bottom)
                anchors.topMargin: page.title === "" ? 0 : 22
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
            }
        }
    }

    Component {
        id: drawing
        Item {
            Canvas {
                id: art
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.42, 150)
                height: width
                property string kind: page.picture
                onKindChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    var s = width / 100;
                    c.scale(s, s);
                    c.strokeStyle = "#A78BFA";
                    c.fillStyle = "#A78BFA";
                    c.lineWidth = 2.6;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    var k = art.kind;
                    if (k === "check") {
                        c.strokeStyle = "#8A8AA0"; c.lineWidth = 2;
                        c.beginPath(); c.arc(50, 50, 46, 0, Math.PI * 2); c.stroke();
                        c.strokeStyle = "#8B5CF6"; c.lineWidth = 4;
                        c.beginPath(); c.moveTo(32, 51); c.lineTo(45, 64); c.lineTo(70, 37); c.stroke();
                    } else if (k === "checklist") {
                        c.strokeStyle = "#A2A2B3"; c.lineWidth = 2.2;
                        c.beginPath(); c.roundedRect(22, 12, 56, 78, 6, 6); c.stroke();
                        c.beginPath(); c.roundedRect(38, 7, 24, 9, 3, 3); c.stroke();
                        for (var i = 0; i < 4; i++) {
                            var y = 32 + i * 15;
                            c.strokeStyle = "#8B5CF6"; c.fillStyle = i < 3 ? "#8B5CF6" : "transparent";
                            c.beginPath(); c.arc(34, y, 4.5, 0, Math.PI * 2);
                            if (i < 3) c.fill(); else c.stroke();
                            if (i < 3) {
                                c.strokeStyle = "#FFFFFF"; c.lineWidth = 1.6;
                                c.beginPath(); c.moveTo(31.8, y); c.lineTo(33.5, y + 1.8); c.lineTo(36.5, y - 1.8); c.stroke();
                            }
                            c.strokeStyle = "#A2A2B3"; c.lineWidth = 2.2;
                            c.beginPath(); c.moveTo(44, y); c.lineTo(68, y); c.stroke();
                        }
                    } else if (k === "globe") {
                        c.beginPath(); c.arc(50, 50, 38, 0, Math.PI * 2); c.stroke();
                        c.beginPath(); c.moveTo(12, 50); c.lineTo(88, 50); c.stroke();
                        c.beginPath(); c.ellipse(33, 12, 34, 76); c.stroke();
                        c.beginPath(); c.moveTo(18, 30); c.lineTo(82, 30); c.moveTo(18, 70); c.lineTo(82, 70); c.stroke();
                    } else if (k === "wifi") {
                        c.beginPath(); c.arc(50, 74, 46, Math.PI * 1.22, Math.PI * 1.78); c.stroke();
                        c.beginPath(); c.arc(50, 74, 31, Math.PI * 1.22, Math.PI * 1.78); c.stroke();
                        c.beginPath(); c.arc(50, 74, 16, Math.PI * 1.22, Math.PI * 1.78); c.stroke();
                        c.beginPath(); c.arc(50, 74, 4, 0, Math.PI * 2); c.fill();
                    } else if (k === "disk") {
                        c.beginPath(); c.roundedRect(14, 26, 72, 48, 6, 6); c.stroke();
                        c.beginPath(); c.moveTo(14, 58); c.lineTo(86, 58); c.stroke();
                        c.beginPath(); c.arc(74, 66, 3, 0, Math.PI * 2); c.fill();
                        c.beginPath(); c.moveTo(24, 66); c.lineTo(52, 66); c.stroke();
                    } else if (k === "user") {
                        c.beginPath(); c.arc(50, 36, 16, 0, Math.PI * 2); c.stroke();
                        c.beginPath(); c.moveTo(20, 84); c.bezierCurveTo(20, 60, 80, 60, 80, 84); c.stroke();
                    } else if (k === "shield") {
                        c.beginPath(); c.moveTo(50, 90); c.bezierCurveTo(50, 90, 84, 74, 84, 46);
                        c.lineTo(84, 20); c.lineTo(50, 9); c.lineTo(16, 20); c.lineTo(16, 46);
                        c.bezierCurveTo(16, 74, 50, 90, 50, 90); c.closePath(); c.stroke();
                        c.beginPath(); c.moveTo(36, 50); c.lineTo(46, 60); c.lineTo(66, 40); c.stroke();
                    } else if (k === "desktop") {
                        c.beginPath(); c.roundedRect(10, 16, 80, 54, 5, 5); c.stroke();
                        c.beginPath(); c.moveTo(40, 84); c.lineTo(60, 84); c.moveTo(50, 70); c.lineTo(50, 84); c.stroke();
                        c.fillStyle = "#8B5CF6";
                        c.beginPath(); c.roundedRect(16, 61, 68, 5, 2, 2); c.fill();
                    }
                }
            }
        }
    }
}
