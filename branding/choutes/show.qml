/*
    ChoutesOS Setup, Installing (the slideshow of Calamares, without slides). The ChoutesOS logo in a turning
    ring, "Installing ChoutesOS", and the five stages of the installation with a tick for each stage that is
    done: Copying ChoutesOS, the ChoutesOS kernel for this processor, the newest updates, the apps, finishing.
    The stage and the line under it come from what the installer writes to /run/choutes-install-status.conf.
    The progress bar, its message and the log button under this page are Calamares' own (stylesheet.qss).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import QtCore
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Slide {
        id: slide
        anchors.fill: parent

        Settings {
            id: progress
            location: "file:///run/choutes-install-status.conf"
        }
        property string status: ""
        property int reached: 0

        function stageOf(text) {
            var s = String(text).toLowerCase();
            if (s === "") return 0;
            if (s.indexOf("finish") >= 0 || s.indexOf("applications are installed") >= 0 || s.indexOf("after the installation") >= 0) return 4;
            if (s.indexOf("application") >= 0 || s.indexOf("flathub") >= 0) return 3;
            if (s.indexOf("update") >= 0) return 2;
            if (s.indexOf("kernel") >= 0 || s.indexOf("nvidia") >= 0 || s.indexOf("driver") >= 0) return 1;
            return slide.reached;
        }
        Timer {
            interval: 1500
            repeat: true
            running: presentation.activatedInCalamares
            triggeredOnStart: true
            onTriggered: {
                progress.sync();
                var s = String(progress.value("status", ""));
                slide.status = s;
                slide.reached = Math.max(slide.reached, slide.stageOf(s));
            }
        }
        readonly property var steps: [
            { "label": qsTr("Copying ChoutesOS"), "detail": qsTr("The system, the desktop and the everyday apps") },
            { "label": qsTr("Installing the ChoutesOS kernel"), "detail": qsTr("Chosen for this processor, from this installation medium") },
            { "label": qsTr("Getting the newest updates"), "detail": qsTr("Only when you chose to install online") },
            { "label": qsTr("Installing your apps"), "detail": qsTr("From Flathub, when you are online") },
            { "label": qsTr("Finishing"), "detail": qsTr("Start-up files and the first restart") }
        ]

        SetupPage {
            anchors.fill: parent
            title: ""
            columnWidth: 760

            Column {
                anchors.centerIn: parent
                width: parent.width
                spacing: 22

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 104
                    height: 104
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            var c = getContext("2d");
                            c.reset();
                            c.lineWidth = 4;
                            c.lineCap = "round";
                            c.strokeStyle = "#1F1F2A";
                            c.beginPath(); c.arc(52, 52, 49, 0, Math.PI * 2); c.stroke();
                            var g = c.createLinearGradient(0, 0, 104, 104);
                            g.addColorStop(0, "#B79CFF");
                            g.addColorStop(1, "#5B3DF5");
                            c.strokeStyle = g;
                            c.beginPath(); c.arc(52, 52, 49, 0, Math.PI * 0.6); c.stroke();
                        }
                        RotationAnimation on rotation {
                            running: presentation.activatedInCalamares
                            loops: Animation.Infinite
                            from: 0; to: 360; duration: 1400
                        }
                    }
                    Image {
                        anchors.centerIn: parent
                        width: 56
                        height: 56
                        source: Qt.resolvedUrl("logo.svg")
                        sourceSize.width: 112
                        sourceSize.height: 112
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                }
                Column {
                    width: parent.width
                    spacing: 6
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("Installing ChoutesOS")
                        color: "#F3F3F7"
                        font.family: "Poppins"
                        font.pixelSize: 30
                        font.weight: Font.DemiBold
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: qsTr("This takes a few minutes. You can leave your computer: it restarts by itself when it is done.")
                        color: "#A2A2B3"
                        font.family: "Inter"
                        font.pixelSize: 14
                        wrapMode: Text.WordWrap
                    }
                }

                Rectangle {
                    width: parent.width
                    height: list.implicitHeight + 24
                    radius: 18
                    color: "#121219"
                    border.width: 1
                    border.color: "#1F1F2A"
                    Column {
                        id: list
                        x: 12
                        y: 12
                        width: parent.width - 24
                        Repeater {
                            model: slide.steps
                            Rectangle {
                                readonly property bool done: index < slide.reached
                                readonly property bool now: index === slide.reached
                                width: list.width
                                height: 62
                                radius: 12
                                color: now ? "#17122A" : "transparent"
                                Item {
                                    id: mark
                                    x: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 28
                                    height: 28
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 14
                                        visible: !parent.parent.now
                                        color: parent.parent.done ? "#8B5CF6" : "transparent"
                                        border.width: parent.parent.done ? 0 : 2
                                        border.color: "#34343F"
                                        Glyph { anchors.centerIn: parent; visible: parent.parent.parent.done; width: 15; height: 15; kind: "check"; stroke: 2.8; tint: "#FFFFFF" }
                                        Text {
                                            anchors.centerIn: parent
                                            visible: !parent.parent.parent.done
                                            text: index + 1
                                            color: "#6E6E84"
                                            font.family: "Inter"
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                        }
                                    }
                                    Canvas {
                                        anchors.fill: parent
                                        visible: parent.parent.now
                                        onPaint: {
                                            var c = getContext("2d");
                                            c.reset();
                                            c.lineWidth = 3;
                                            c.lineCap = "round";
                                            c.strokeStyle = "#2A2140";
                                            c.beginPath(); c.arc(14, 14, 11.5, 0, Math.PI * 2); c.stroke();
                                            c.strokeStyle = "#A78BFA";
                                            c.beginPath(); c.arc(14, 14, 11.5, 0, Math.PI * 0.75); c.stroke();
                                        }
                                        RotationAnimation on rotation {
                                            running: presentation.activatedInCalamares
                                            loops: Animation.Infinite
                                            from: 0; to: 360; duration: 900
                                        }
                                    }
                                }
                                Column {
                                    anchors.left: mark.right
                                    anchors.leftMargin: 16
                                    anchors.right: parent.right
                                    anchors.rightMargin: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3
                                    Text {
                                        text: modelData.label
                                        color: parent.parent.now || parent.parent.done ? "#F3F3F7" : "#8A8AA0"
                                        font.family: "Inter"
                                        font.pixelSize: 15
                                        font.weight: parent.parent.now ? Font.DemiBold : Font.Medium
                                    }
                                    Text {
                                        width: parent.width
                                        text: parent.parent.now && slide.status !== "" ? slide.status : modelData.detail
                                        color: parent.parent.now ? "#B79CFF" : "#6E6E84"
                                        font.family: "Inter"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
