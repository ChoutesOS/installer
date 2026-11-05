/*
    ChoutesOS installer sidebar: the ChoutesOS logo and a vertical step indicator.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.ui 1.0
import io.calamares.core 1.0

import QtQuick 2.15

Rectangle {
    id: sidebar

    readonly property color accent: "#5B18E5"
    readonly property color accentLight: "#9660F8"
    readonly property color textNormal: "#EEECF6"
    readonly property color textMuted: "#8C86A3"
    readonly property color textDim: "#5F5A75"
    readonly property color line: "#2A2440"
    readonly property int current: ViewManager.currentStepIndex

    // The "&" of keyboard mnemonics is not shown in Qt Quick text.
    function plain(label) {
        return String(label).replace(/&&/g, "\u0001").replace(/&/g, "").replace(/\u0001/g, "&")
    }

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#120D20" }
        GradientStop { position: 1.0; color: "#0B0912" }
    }

    // Soft purple light behind the logo.
    Rectangle {
        width: parent.width * 1.4
        height: width
        radius: width / 2
        x: (parent.width - width) / 2
        y: -width * 0.72
        color: "#5B18E5"
        opacity: 0.18
    }

    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 1
        color: "#221D33"
    }

    Image {
        id: logo
        anchors.top: parent.top
        anchors.topMargin: 26
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - 36, 156)
        height: width / 4
        source: "wordmark.png"
        sourceSize.width: width * 2
        sourceSize.height: height * 2
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }

    Text {
        id: caption
        anchors.top: logo.bottom
        anchors.topMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter
        text: "INSTALLER"
        color: sidebar.accentLight
        font.family: "Inter"
        font.pixelSize: 10
        font.weight: Font.DemiBold
        font.letterSpacing: 3
    }

    Column {
        id: steps
        anchors.top: caption.bottom
        anchors.topMargin: 30
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 4

        Repeater {
            id: stepRepeater
            model: ViewManager

            Item {
                id: step
                readonly property bool isCurrent: index === sidebar.current
                readonly property bool isDone: index < sidebar.current
                readonly property bool isLast: index === stepRepeater.count - 1
                width: steps.width
                height: 38

                // Line to the next step.
                Rectangle {
                    visible: !step.isLast
                    x: 18
                    y: parent.height / 2 + 12
                    width: 2
                    height: parent.height + steps.spacing - 24
                    radius: 1
                    color: step.isDone ? sidebar.accentLight : sidebar.line
                    Behavior on color { ColorAnimation { duration: 200 } }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: "#5B18E5"
                    opacity: step.isCurrent ? 0.22 : 0
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                }

                Rectangle {
                    visible: step.isCurrent
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: 18
                    radius: 2
                    color: sidebar.accentLight
                }

                // Glow around the current step.
                Rectangle {
                    anchors.centerIn: marker
                    width: 30
                    height: 30
                    radius: 15
                    color: "transparent"
                    border.width: 3
                    border.color: "#669660F8"
                    visible: step.isCurrent
                }

                Rectangle {
                    id: marker
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    radius: 11
                    color: step.isCurrent ? sidebar.accent : (step.isDone ? "#7C46F3" : "#17131F")
                    border.width: step.isCurrent || step.isDone ? 0 : 1.5
                    border.color: "#3A3354"
                    Behavior on color { ColorAnimation { duration: 200 } }

                    Text {
                        anchors.centerIn: parent
                        visible: !step.isDone
                        text: String(index + 1)
                        color: step.isCurrent ? "#FFFFFF" : sidebar.textMuted
                        font.family: "Inter"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    Canvas {
                        anchors.fill: parent
                        visible: step.isDone
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = "#FFFFFF"
                            ctx.lineWidth = 2
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.beginPath()
                            ctx.moveTo(width * 0.30, height * 0.52)
                            ctx.lineTo(width * 0.45, height * 0.66)
                            ctx.lineTo(width * 0.71, height * 0.37)
                            ctx.stroke()
                        }
                    }
                }

                Text {
                    anchors.left: marker.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: sidebar.plain(display)
                    elide: Text.ElideRight
                    color: step.isCurrent ? "#FFFFFF" : (step.isDone ? sidebar.textNormal : sidebar.textMuted)
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: step.isCurrent ? Font.DemiBold : Font.Normal
                }
            }
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 16
        spacing: 10

        Rectangle {
            width: parent.width
            height: 1
            color: "#221D33"
        }

        Item {
            width: parent.width
            height: 22

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: Branding.versionedName()
                color: sidebar.textDim
                font.family: "Inter"
                font.pixelSize: 11
            }

            Rectangle {
                id: aboutButton
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: aboutLabel.implicitWidth + 16
                height: 22
                radius: 11
                color: aboutArea.containsMouse ? "#2A2440" : "transparent"
                border.width: 1
                border.color: "#2A2440"

                Text {
                    id: aboutLabel
                    anchors.centerIn: parent
                    text: qsTr("About")
                    color: aboutArea.containsMouse ? "#FFFFFF" : sidebar.textMuted
                    font.family: "Inter"
                    font.pixelSize: 11
                }

                MouseArea {
                    id: aboutArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (typeof debug !== "undefined") debug.about()
                }
            }
        }
    }
}
