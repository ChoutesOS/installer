/*
    ChoutesOS Setup, Installing (slideshow; pack 321, in the ChoutesOS 27 design). Left: pictures of
    ChoutesOS (made from the real windows when the image is built: /usr/share/choutes/setup-slides) with one
    sentence and dots; right: "Installing ChoutesOS", the step that runs now (from what online-update.sh
    writes to /run/choutes-install-status.conf) and, on request, the details. The progress bar and the
    status line under it are Calamares' own, styled in stylesheet.qss.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import QtCore
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Slide {
        id: slide
        x: 0
        y: 0
        width: parent.width
        height: parent.height

        Settings {
            id: progress
            location: "file:///run/choutes-install-status.conf"
        }
        property string status: ""
        property var history: []
        property bool details: false
        property int shown: 0

        Timer {
            interval: 2000
            repeat: true
            running: presentation.activatedInCalamares
            triggeredOnStart: true
            onTriggered: {
                progress.sync();
                var s = String(progress.value("status", ""));
                if (s !== "" && s !== slide.status) {
                    var h = slide.history.slice(-11);
                    h.push(Qt.formatTime(new Date(), "hh:mm:ss") + "  " + s);
                    slide.history = h;
                }
                slide.status = s;
            }
        }
        Timer {
            interval: 7000
            repeat: true
            running: presentation.activatedInCalamares
            onTriggered: slide.shown = (slide.shown + 1) % slide.slides.length
        }

        readonly property int stage: {
            var s = slide.status.toLowerCase();
            if (s === "") return 0;
            if (s.indexOf("application") >= 0 || s.indexOf("flathub") >= 0) return 3;
            if (s.indexOf("kernel") >= 0 || s.indexOf("nvidia") >= 0) return 2;
            return 1;
        }
        readonly property var steps: [qsTr("Copying ChoutesOS"), qsTr("Getting the newest updates"),
                                      qsTr("Installing the kernel for this computer"), qsTr("Installing your apps")]
        readonly property var slides: [
            { "file": "software.png", "text": qsTr("Get apps and games in one click from Software.") },
            { "file": "updates.png", "text": qsTr("Updates install while you work. Only the few that need a restart wait for one.") },
            { "file": "start.png", "text": qsTr("Select the ChoutesOS button to open Start: your apps, files and settings in one place.") },
            { "file": "settings.png", "text": qsTr("Settings has everything in one window: drivers, the kernel, restore points and more.") }
        ]

        Rectangle {
            anchors.fill: parent
            color: "#08080C"
        }

        // Left: the picture, its sentence and the dots.
        Item {
            id: left
            x: Math.round(parent.width * 0.04)
            width: Math.round(parent.width * 0.52)
            height: parent.height
            Rectangle {
                id: frame
                y: Math.round(parent.height * 0.12)
                width: parent.width
                height: Math.round(width * 9 / 16)
                radius: 6
                clip: true
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#2A1458" }
                    GradientStop { position: 1.0; color: "#7A2BB8" }
                }
                Image {
                    id: shot
                    anchors.centerIn: parent
                    width: parent.width * 0.80
                    height: parent.height * 0.80
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    smooth: true
                    source: "file:///usr/share/choutes/setup-slides/" + slide.slides[slide.shown].file
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 400 } }
                }
                Image {         // when a picture is missing: the default wallpaper
                    anchors.fill: parent
                    visible: shot.status === Image.Error
                    fillMode: Image.PreserveAspectCrop
                    source: "file:///usr/share/wallpapers/Choutes-Day/contents/images/1920x1080.png"
                }
            }
            Text {
                id: caption
                anchors.top: frame.bottom
                anchors.topMargin: 18
                width: parent.width
                text: slide.slides[slide.shown].text
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 16
                wrapMode: Text.WordWrap
            }
            Row {
                anchors.top: caption.bottom
                anchors.topMargin: 12
                spacing: 6
                Repeater {
                    model: slide.slides.length
                    Rectangle {
                        width: index === slide.shown ? 16 : 6
                        height: 6
                        radius: 3
                        color: index === slide.shown ? "#8B5CF6" : "#4A4A5A"
                        Behavior on width { NumberAnimation { duration: 200 } }
                    }
                }
            }
        }

        // Right: what happens now.
        Column {
            x: left.x + left.width + Math.round(parent.width * 0.04)
            y: Math.round(parent.height * 0.12)
            width: parent.width - x - Math.round(parent.width * 0.04)
            spacing: 10
            Text {
                text: qsTr("Installing ChoutesOS")
                color: "#FFFFFF"
                font.family: "Poppins"
                font.pixelSize: 26
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: qsTr("This takes a few minutes. You can leave your PC alone.")
                color: "#A2A2B3"
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
            Item { width: 1; height: 8 }
            Row {
                spacing: 12
                Item {
                    width: 22
                    height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    Canvas {
                        id: spinner
                        anchors.fill: parent
                        onPaint: {
                            var c = getContext("2d");
                            c.reset();
                            c.lineWidth = 2.4;
                            c.strokeStyle = "#33333F";
                            c.beginPath(); c.arc(11, 11, 9, 0, Math.PI * 2); c.stroke();
                            c.strokeStyle = "#8B5CF6";
                            c.lineCap = "round";
                            c.beginPath(); c.arc(11, 11, 9, 0, Math.PI * 0.6); c.stroke();
                        }
                        RotationAnimation on rotation {
                            running: presentation.activatedInCalamares
                            loops: Animation.Infinite
                            from: 0; to: 360; duration: 1000
                        }
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        text: slide.steps[slide.stage]
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: qsTr("Step %1 of %2").arg(slide.stage + 1).arg(slide.steps.length)
                        color: "#8A8AA0"
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                }
            }
            Item { width: 1; height: 6 }
            Text {
                text: slide.details ? qsTr("Hide details") : qsTr("Show details")
                color: "#A78BFA"
                font.family: "Inter"
                font.pixelSize: 13
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: slide.details = !slide.details
                }
            }
            Rectangle {
                visible: slide.details
                width: parent.width
                height: Math.min(260, logText.implicitHeight + 20)
                radius: 4
                color: "#08080C"
                border.width: 1
                border.color: "#22222C"
                clip: true
                Text {
                    id: logText
                    x: 10
                    y: 10
                    width: parent.width - 20
                    text: slide.history.length ? slide.history.join("\n") : qsTr("Copying the system to the disk...")
                    color: "#C9C9D6"
                    font.family: "monospace"
                    font.pixelSize: 11
                    wrapMode: Text.WrapAnywhere
                }
            }
        }
    }
}
