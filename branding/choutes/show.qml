/*
    Choutes Project installer: small games while the system is installed, instead of slides.
    Four games to choose from (Road Racer, Star Catcher, Snake, Bricks), with sound effects, played
    with the keyboard only (the arrow keys; 1 to 4 choose the game). A game runs only while it has the
    keyboard; until then it asks for one click on it. Each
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

    // The keys go to the game first (the slideshow would use the arrow keys to change slides).
    Keys.priority: Keys.BeforeItem
    Keys.forwardTo: stage.item ? [stage.item] : []
    Keys.onPressed: (event) => {
        var n = event.key - Qt.Key_1;
        if (n >= 0 && n < slide.games.length) { slide.pick(n); event.accepted = true; }
    }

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
            { name: "Road Racer", file: "game-racer.qml", hint: "Change lanes with the left and right arrow keys. Pick up the coins, pass the cars." },
            { name: "Star Catcher", file: "game-stars.qml", hint: "Catch the falling stars. Move with the left and right arrow keys." },
            { name: "Snake", file: "game-snake.qml", hint: "Steer with the arrow keys and eat the gold dots." },
            { name: "Bricks", file: "game-bricks.qml", hint: "Keep the ball up with the paddle (left and right arrow keys) and clear the bricks." }
        ]
        function sfx(name) { if (sounds.item) sounds.item.play(name); }
        function pick(n) {
            if (slide.current !== n) {
                slide.current = n;
                slide.sfx("start");
            }
            if (stage.item) stage.item.forceActiveFocus();
        }
        readonly property bool playing: stage.item !== null && stage.item.activeFocus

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
                            onClicked: slide.pick(index)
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
                // Only while the game has the keyboard (nothing happens behind the player's back).
                item.running = Qt.binding(function() { return presentation.activatedInCalamares && item.activeFocus; });
                item.sound.connect(slide.sfx);
                item.forceActiveFocus();
            }
        }

        // Until the game has the keyboard: one click on it (the installer window keeps the keyboard
        // for its buttons until then).
        Rectangle {
            anchors.centerIn: stage
            visible: presentation.activatedInCalamares && stage.item !== null && !slide.playing
            width: askText.implicitWidth + 48
            height: 52
            radius: 26
            color: "#7C46F3"
            border.width: 1
            border.color: "#9660F8"
            Text {
                id: askText
                anchors.centerIn: parent
                text: "Click here once, then play with the arrow keys"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
        }
        // The game asks for the keyboard again when it lost it (another page, a dialog).
        Timer {
            interval: 1500
            repeat: true
            running: presentation.activatedInCalamares && stage.item !== null && !slide.playing
            onTriggered: stage.item.forceActiveFocus()
        }

        // The sound effects (silently absent when sound cannot be played).
        Loader {
            id: sounds
            source: Qt.resolvedUrl("game-sounds.qml")
        }
    }
}
