/*
    ChoutesOS Setup, last page (finishedq). After a successful installation: a large tick, "ChoutesOS is
    installed" and a ring that counts down 10 seconds, then the computer restarts by itself into the new system
    (the installer set it as the next start; nothing has to be pressed); Restart now restarts at once. When the
    installation failed nothing restarts: the page says what went wrong, and Close Setup closes it.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0
import QtQuick

SetupPage {
    id: page
    picture: "check"
    title: ""
    readonly property int total: 10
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

    component Button: Rectangle {
        id: button
        property string label
        property bool primary: true
        signal activated()
        width: text.implicitWidth + 48
        height: 46
        radius: 12
        color: primary ? (area.pressed ? "#6D28D9" : (area.containsMouse ? "#9D74F8" : "#8B5CF6"))
                       : (area.containsMouse ? "#20202B" : "#17171F")
        border.width: primary ? 0 : 1
        border.color: "#2A2A36"
        Text { id: text; anchors.centerIn: parent; text: button.label; color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 15; font.weight: Font.DemiBold }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: button.activated() }
    }

    // Installed.
    Column {
        visible: !page.failed
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        width: Math.min(parent.width, 560)
        spacing: 18

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 132
            height: 132
            Canvas {
                id: ring
                anchors.fill: parent
                property real share: page.secondsLeft / page.total
                onShareChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    c.lineWidth = 5;
                    c.lineCap = "round";
                    c.strokeStyle = "#24242F";
                    c.beginPath(); c.arc(66, 66, 62, 0, Math.PI * 2); c.stroke();
                    c.strokeStyle = "#8B5CF6";
                    c.beginPath(); c.arc(66, 66, 62, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * share); c.stroke();
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 104
                height: 104
                radius: 52
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#9D74F8" }
                    GradientStop { position: 1.0; color: "#5B3DF5" }
                }
                Glyph { anchors.centerIn: parent; width: 52; height: 52; kind: "check"; stroke: 2.4; tint: "#FFFFFF" }
            }
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("ChoutesOS is installed")
            color: "#F3F3F7"
            font.family: "Poppins"
            font.pixelSize: 32
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Your computer restarts into ChoutesOS by itself in %1 seconds. Take out the USB stick when you see the ChoutesOS logo.").arg(page.secondsLeft)
            color: "#A2A2B3"
            font.family: "Inter"
            font.pixelSize: 15
            lineHeight: 1.35
            wrapMode: Text.WordWrap
        }
        Item { width: 1; height: 6 }
        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            label: qsTr("Restart now")
            onActivated: page.restartNow()
        }
    }

    // Failed.
    Column {
        visible: page.failed
        anchors.fill: parent
        spacing: 16
        Row {
            spacing: 18
            Rectangle {
                width: 56
                height: 56
                radius: 16
                color: "#2A1218"
                Glyph { anchors.centerIn: parent; width: 28; height: 28; kind: "warning"; tint: "#F87171" }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text { text: qsTr("ChoutesOS could not be installed"); color: "#F3F3F7"; font.family: "Poppins"; font.pixelSize: 28; font.weight: Font.DemiBold }
                Text { text: qsTr("Nothing restarts. The reason is below; ask for help with it on the ChoutesOS Discord server."); color: "#A2A2B3"; font.family: "Inter"; font.pixelSize: 14 }
            }
        }
        Text {
            width: parent.width
            text: config.failureMessage !== "" ? config.failureMessage : qsTr("The installation stopped.")
            color: "#FFD9DE"
            font.family: "Inter"
            font.pixelSize: 15
            font.weight: Font.DemiBold
            wrapMode: Text.WordWrap
        }
        Rectangle {
            visible: config.failureDetails !== ""
            width: parent.width
            height: Math.min(parent.height - y - 70, details.implicitHeight + 32)
            radius: 14
            color: "#121219"
            border.width: 1
            border.color: "#1F1F2A"
            clip: true
            Flickable {
                anchors.fill: parent
                anchors.margins: 16
                contentHeight: details.implicitHeight
                clip: true
                Text {
                    id: details
                    width: parent.width
                    text: config.failureDetails
                    color: "#C9C9D6"
                    font.family: "monospace"
                    font.pixelSize: 12
                    wrapMode: Text.WrapAnywhere
                }
            }
        }
        Button {
            label: qsTr("Close Setup")
            primary: false
            onActivated: ViewManager.quit()
        }
    }
}
