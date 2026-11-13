/*
    Choutes Project installer, last page. After a successful installation the computer restarts by
    itself after 15 seconds: a ring empties and the number counts down every second. Restart
    Now restarts at once; Stay in the Live System stops the countdown. When the installation
    failed, nothing restarts: the page says what went wrong.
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
    property bool stopped: false
    readonly property bool failed: config.failed

    function restartNow() {
        page.counting = false;
        config.doRestart(true);
    }

    function onActivate() {
        if (!page.failed && !page.stopped) {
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
                tick.restart();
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

        // The countdown: a ring that empties and the number of seconds left.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 168
            height: 168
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
                    var r = width / 2 - 8;
                    ctx.lineWidth = 8;
                    ctx.lineCap = "round";
                    ctx.strokeStyle = "#2E2843";
                    ctx.beginPath();
                    ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
                    ctx.stroke();
                    ctx.strokeStyle = page.stopped ? "#6B6585" : "#9660F8";
                    ctx.beginPath();
                    ctx.arc(width / 2, height / 2, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * shown);
                    ctx.stroke();
                }
            }

            Text {
                id: number
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -8
                text: page.stopped ? "✓" : page.secondsLeft
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 64
                font.weight: Font.Bold
                SequentialAnimation {
                    id: tick
                    NumberAnimation { target: number; property: "scale"; from: 1.25; to: 1; duration: 350; easing.type: Easing.OutBack }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: number.bottom
                anchors.topMargin: -4
                visible: !page.stopped
                text: page.secondsLeft === 1 ? qsTr("second") : qsTr("seconds")
                color: "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 13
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
                  : page.stopped
                    ? qsTr("Restart the computer when you are ready. Remove the installation medium when the screen goes dark.")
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
                visible: !page.failed && !page.stopped
                text: qsTr("Stay in the Live System")
                onClicked: {
                    page.counting = false;
                    page.stopped = true;
                    ring.requestPaint();
                }
            }
            Controls.Button {
                visible: page.failed || page.stopped
                text: qsTr("Close Installer")
                icon.name: "application-exit"
                onClicked: ViewManager.quit()
            }
        }
    }
}
