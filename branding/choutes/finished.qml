/*
    ChoutesOS Setup, last page (finishedq; pack 321, in the ChoutesOS 27 design). After a successful
    installation: a large check on the left, "ChoutesOS is installed" and a countdown of 15 seconds, then the
    computer restarts by itself; Restart now restarts at once. When the installation failed nothing
    restarts: the page says what went wrong, and Close Setup closes it.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0
import QtQuick

SetupPage {
    id: page
    picture: page.failed ? "shield" : "check"
    title: page.failed ? qsTr("ChoutesOS could not be installed") : qsTr("ChoutesOS is installed")
    subtitle: page.failed ? qsTr("Nothing restarts. The reason is shown below; ask for help with it on the ChoutesOS Discord server.")
                          : qsTr("Your PC restarts to finish. Take out the USB stick when the screen goes dark.")

    readonly property int total: 15
    property int secondsLeft: total
    property bool counting: false
    readonly property bool failed: config.failed

    function restartNow() {
        page.counting = false;
        config.doRestart(true);
    }
    function onActivate() {
        if (!page.failed) {
            page.secondsLeft = page.total;
            page.counting = true;
        }
    }
    function onLeave() {
        page.counting = false;
    }

    Timer {
        interval: 1000
        repeat: true
        running: page.counting
        onTriggered: {
            if (page.secondsLeft > 1) {
                page.secondsLeft -= 1;
            } else {
                page.secondsLeft = 0;
                page.restartNow();
            }
        }
    }

    Item {
        anchors.fill: parent

        Row {
            visible: !page.failed
            spacing: 12
            Canvas {
                id: spinner
                width: 26
                height: 26
                anchors.verticalCenter: parent.verticalCenter
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    c.lineWidth = 2.6;
                    c.strokeStyle = "#33333F";
                    c.beginPath(); c.arc(13, 13, 10.5, 0, Math.PI * 2); c.stroke();
                    c.strokeStyle = "#8B5CF6";
                    c.lineCap = "round";
                    c.beginPath(); c.arc(13, 13, 10.5, 0, Math.PI * 0.7); c.stroke();
                }
                RotationAnimation on rotation {
                    running: page.counting
                    loops: Animation.Infinite
                    from: 0; to: 360; duration: 1000
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Restarting in %1 s").arg(page.secondsLeft)
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 16
            }
        }

        Column {
            visible: page.failed
            width: parent.width
            spacing: 10
            Text {
                width: parent.width
                text: config.failureMessage !== "" ? config.failureMessage : qsTr("The installation stopped.")
                color: "#FFD9DE"
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Rectangle {
                visible: config.failureDetails !== ""
                width: parent.width
                height: Math.min(240, details.implicitHeight + 20)
                radius: 4
                color: "#08080C"
                border.width: 1
                border.color: "#22222C"
                clip: true
                Text {
                    id: details
                    x: 10
                    y: 10
                    width: parent.width - 20
                    text: config.failureDetails
                    color: "#C9C9D6"
                    font.family: "monospace"
                    font.pixelSize: 11
                    wrapMode: Text.WrapAnywhere
                }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 48
            width: parent.width - 160
            text: qsTr("ChoutesOS Setup uses Calamares, free software under the GNU GPL 3.0 or later. ChoutesOS is developed by Choutes Project.")
            color: "#8A8AA0"
            font.family: "Inter"
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: label.implicitWidth + 36
            height: 34
            radius: 4
            color: area.pressed ? "#6D28D9" : (area.containsMouse ? "#8B5CF6" : "#7C3AED")
            Text {
                id: label
                anchors.centerIn: parent
                text: page.failed ? qsTr("Close Setup") : qsTr("Restart now")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: page.failed ? ViewManager.quit() : page.restartNow()
            }
        }
    }
}
