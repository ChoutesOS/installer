/*
    Choutes Project installer page: multimedia codecs. The codecs are on the installation medium;
    without the tick, the codec packages that nothing else needs are removed after the
    installation (shellprocess@codecs). The choice is shared through the installer settings file.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtCore

Rectangle {
    id: page
    color: "#15131F"

    property bool codecs: true

    Settings {
        id: shared
        location: "file:///run/choutesos-installer.conf"
    }
    function publish() {
        shared.setValue("codecs", page.codecs)
        shared.sync()
    }
    onCodecsChanged: publish()
    Component.onCompleted: publish()

    Column {
        id: content
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 36
        width: Math.min(parent.width - 64, 640)
        spacing: 18

        Text {
            width: parent.width
            text: qsTr("Multimedia codecs")
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 24
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: qsTr("Codecs play music and videos in their many formats. They are on this installation medium, so no internet connection is needed.")
            color: "#B4AFC8"
            font.family: "Inter"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Rectangle {
            width: parent.width
            height: 104
            radius: 14
            color: page.codecs ? "#241A3F" : (cardArea.containsMouse ? "#1E1A2C" : "#1A1726")
            border.width: page.codecs ? 2 : 1
            border.color: page.codecs ? "#7C46F3" : "#2E2843"
            Behavior on color { ColorAnimation { duration: 120 } }

            Rectangle {
                id: icon
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                width: 44
                height: 44
                radius: 12
                color: page.codecs ? "#3A2A66" : "#262236"
                // Play symbol in a rounded frame.
                Canvas {
                    anchors.centerIn: parent
                    width: 24
                    height: 24
                    onPaint: {
                        var c = getContext("2d");
                        c.reset();
                        c.strokeStyle = "#CDB8FF";
                        c.fillStyle = "#CDB8FF";
                        c.lineWidth = 2;
                        c.lineJoin = "round";
                        c.beginPath();
                        c.roundedRect(2, 4, 20, 16, 3, 3);
                        c.stroke();
                        c.beginPath();
                        c.moveTo(10, 8.5);
                        c.lineTo(15.5, 12);
                        c.lineTo(10, 15.5);
                        c.closePath();
                        c.fill();
                    }
                }
            }
            Column {
                anchors.left: icon.right
                anchors.leftMargin: 16
                anchors.right: box.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Text {
                    text: qsTr("Install multimedia codecs")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: qsTr("Recommended. MP3, AAC, H.264, H.265/HEVC, and other audio and video formats in every application.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
            Rectangle {
                id: box
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                radius: 6
                color: page.codecs ? "#5B18E5" : "transparent"
                border.width: page.codecs ? 0 : 2
                border.color: "#4A4361"
                Canvas {
                    anchors.fill: parent
                    visible: page.codecs
                    onVisibleChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d");
                        c.reset();
                        c.strokeStyle = "#FFFFFF";
                        c.lineWidth = 2.4;
                        c.lineCap = "round";
                        c.lineJoin = "round";
                        c.beginPath();
                        c.moveTo(5.5, 11.5);
                        c.lineTo(9.5, 15.5);
                        c.lineTo(16.5, 7);
                        c.stroke();
                    }
                }
            }
            MouseArea {
                id: cardArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: page.codecs = !page.codecs
            }
        }

        Text {
            width: parent.width
            visible: !page.codecs
            text: qsTr("Without the codecs, some music and video files will not play until the codecs are installed later.")
            color: "#F2B84B"
            font.family: "Inter"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
