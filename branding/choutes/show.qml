/*
    Choutes Project installer: small games while the system is installed, instead of slides.
    Four games to choose from (Road Racer, Star Catcher, Snake, Bricks), with sound effects. Each
    game is its own file (game-*.qml) loaded on demand; the sounds are loaded separately
    (game-sounds.qml), so the games still work silently where sound is not available. Light
    enough (one timer per game) for older computers.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import QtCore
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Rectangle {
        anchors.fill: parent
        color: "#08060F"
    }

    Slide {
        id: slide
        x: 0
        y: 0
        width: parent.width
        height: parent.height
        clip: true

        property int current: 0
        readonly property var games: [
            { name: "Road Racer", file: "game-racer.qml", hint: "Change lanes with the arrow keys or a click. Pick up the coins, pass the cars." },
            { name: "Star Catcher", file: "game-stars.qml", hint: "Catch the falling stars. Move with the mouse or the arrow keys." },
            { name: "Snake", file: "game-snake.qml", hint: "Steer with the arrow keys and eat the gold dots." },
            { name: "Bricks", file: "game-bricks.qml", hint: "Keep the ball up with the paddle and clear the bricks." }
        ]
        function sfx(name) { if (sounds.item) sounds.item.play(name); }

        // What the installer is doing now (written by online-update.sh during the long step).
        Settings {
            id: progress
            location: "file:///run/choutes-install-status.conf"
        }
        property string status: ""
        Timer {
            interval: 2000
            repeat: true
            running: presentation.activatedInCalamares
            onTriggered: { progress.sync(); slide.status = String(progress.value("status", "")); }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#120B2A" }
                GradientStop { position: 1.0; color: "#08060F" }
            }
        }

        // Heading, the choice of game, and the score.
        Column {
            x: 32
            y: 22
            spacing: 6
            Text {
                text: "Choutes Project is being installed"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 22
                font.weight: Font.Bold
            }
            Text {
                visible: slide.status !== ""
                text: slide.status
                color: "#CDB0FF"
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
            Text {
                text: slide.games[slide.current].hint
                color: "#B8AEDB"
                font.family: "Inter"
                font.pixelSize: 14
            }
            Row {
                spacing: 8
                topPadding: 6
                Repeater {
                    model: slide.games.length
                    Rectangle {
                        required property int index
                        width: label.implicitWidth + 28
                        height: 32
                        radius: 16
                        color: slide.current === index ? "#7C46F3" : (mouse.containsMouse ? "#2A2440" : "#1C1438")
                        border.width: 1
                        border.color: slide.current === index ? "#9660F8" : "#3A2A6E"
                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: slide.games[index].name
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (slide.current !== index) {
                                    slide.current = index;
                                    slide.sfx("start");
                                }
                                if (stage.item) stage.item.forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 32
            y: 26
            width: scoreRow.implicitWidth + 36
            height: 48
            radius: 24
            color: "#1C1438"
            border.width: 1
            border.color: "#3A2A6E"
            Row {
                id: scoreRow
                anchors.centerIn: parent
                spacing: 18
                Text {
                    text: "Score " + (stage.item ? stage.item.score : 0)
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                Text {
                    text: "Best " + (stage.item ? stage.item.best : 0)
                    color: "#B8AEDB"
                    font.family: "Inter"
                    font.pixelSize: 16
                }
            }
        }

        // The game, below the heading (nothing falls over the text).
        Loader {
            id: stage
            x: 0
            y: 150
            width: parent.width
            height: parent.height - 150
            clip: true
            source: Qt.resolvedUrl(slide.games[slide.current].file)
            onLoaded: {
                item.anchors.fill = stage;
                item.running = Qt.binding(function() { return presentation.activatedInCalamares; });
                item.sound.connect(slide.sfx);
                item.forceActiveFocus();
            }
        }

        // The sound effects (silently absent when sound cannot be played).
        Loader {
            id: sounds
            source: Qt.resolvedUrl("game-sounds.qml")
        }
    }
}
