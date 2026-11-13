/*
    Choutes Project installer, last page. After a successful installation the computer restarts by
    itself after 15 seconds: the Choutes Project mascot celebrates inside a ring that empties
    while the seconds count down. Restart Now restarts at once. When the installation failed,
    nothing restarts: the page says what went wrong, and Close Installer closes it.
    Used by the finishedq module (finishedq.conf: qmlFilename finished).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0
import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: page
    color: "#15131F"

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
            ring.requestPaint();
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

    Column {
        anchors.centerIn: parent
        width: Math.min(parent.width - 96, 640)
        spacing: 18

        // The countdown: the mascot inside a ring that empties.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 196
            height: 196
            visible: !page.failed

            Canvas {
                id: ring
                anchors.fill: parent
                property real shown: page.counting || page.secondsLeft < page.total ? page.secondsLeft / page.total : 1
                Behavior on shown { NumberAnimation { duration: 950; easing.type: Easing.Linear } }
                onShownChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    var r = width / 2 - 6;
                    ctx.lineWidth = 6;
                    ctx.lineCap = "round";
                    ctx.strokeStyle = "#2E2843";
                    ctx.beginPath();
                    ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
                    ctx.stroke();
                    ctx.strokeStyle = "#9660F8";
                    ctx.beginPath();
                    ctx.arc(width / 2, height / 2, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * shown);
                    ctx.stroke();
                }
            }

            Image {
                id: mascot
                anchors.centerIn: parent
                height: 132
                width: 132
                source: "file:///usr/share/choutesos/mascot/celebrate.svg"
                sourceSize.height: 264
                fillMode: Image.PreserveAspectFit
                smooth: true
                transform: Translate { id: hop }
                SequentialAnimation {
                    running: page.counting
                    loops: Animation.Infinite
                    NumberAnimation { target: hop; property: "y"; from: 0; to: -10; duration: 420; easing.type: Easing.OutQuad }
                    NumberAnimation { target: hop; property: "y"; from: -10; to: 0; duration: 420; easing.type: Easing.InQuad }
                    PauseAnimation { duration: 260 }
                }
            }
        }

        // A failed installation: a warning instead of the countdown.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: page.failed
            width: 96
            height: 96
            radius: 48
            color: "#2A2415"
            border.width: 1
            border.color: "#5C4B22"
            Text {
                anchors.centerIn: parent
                text: "!"
                color: "#F2B84B"
                font.family: "Inter"
                font.pixelSize: 48
                font.weight: Font.Bold
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: page.failed ? qsTr("The installation did not finish")
                              : qsTr("Choutes Project is installed")
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 30
            font.weight: Font.Bold
            wrapMode: Text.WordWrap
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: page.failed
                  ? (config.failureMessage !== "" ? config.failureMessage
                     : qsTr("Ask on the Choutes Project Discord server for help, and send the installation log (installation.log in the home folder of the live system)."))
                  : qsTr("Your computer restarts by itself in %n second(s). Remove the installation medium when the screen goes dark.", "", page.secondsLeft)
            color: "#B4AFC8"
            font.family: "Inter"
            font.pixelSize: 15
            wrapMode: Text.WordWrap
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            visible: page.failed && config.failureDetails !== ""
            text: config.failureDetails
            color: "#8E88A6"
            font.family: "JetBrains Mono"
            font.pixelSize: 11
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 8
            elide: Text.ElideRight
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12
            topPadding: 8

            Controls.Button {
                visible: !page.failed
                text: qsTr("Restart Now")
                icon.name: "system-reboot"
                highlighted: true
                onClicked: page.restartNow()
            }
            Controls.Button {
                visible: page.failed
                text: qsTr("Close Installer")
                icon.name: "application-exit"
                onClicked: ViewManager.quit()
            }
        }
    }
}
