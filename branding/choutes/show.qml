/*
    Choutes Project installer: a small game while the system is installed, instead of slides.

    Star Catcher: stars fall from the top; move the catcher (mouse, touch, or the arrow keys)
    to catch them. Purple stars give one point, gold stars three. Nothing is lost when a star
    falls past, so it never gets stressful, and the installation goes on by itself. The game is
    light (one timer, a few items) so that it runs smoothly on older computers too.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Rectangle {
        anchors.fill: parent
        color: "#08060F"
    }

    Slide {
        id: game
        x: 0
        y: 0
        width: parent.width
        height: parent.height
        clip: true
        focus: true

        property int score: 0
        property int best: 0
        property int caught: 0
        property real catcherX: width / 2
        readonly property real catcherWidth: Math.max(90, width * 0.12)
        readonly property real catcherY: height - 70
        property var stars: []
        property int keyDirection: 0

        // The background: a soft purple glow and a few still dots.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#120B2A" }
                GradientStop { position: 1.0; color: "#08060F" }
            }
        }
        Repeater {
            model: 40
            Rectangle {
                required property int index
                width: 2 + (index % 3)
                height: width
                radius: width / 2
                color: "#CDB0FF"
                opacity: 0.12 + (index % 5) * 0.05
                x: (index * 97 % 1000) / 1000 * game.width
                y: (index * 61 % 1000) / 1000 * game.height * 0.85
            }
        }

        // Heading and score.
        Column {
            x: 32
            y: 26
            spacing: 6
            Text {
                text: "Choutes Project is being installed"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 22
                font.weight: Font.Bold
            }
            Text {
                text: "Catch the falling stars while you wait. Move with the mouse or the arrow keys."
                color: "#B8AEDB"
                font.family: "Inter"
                font.pixelSize: 14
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
                    text: "Score " + game.score
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                Text {
                    text: "Best " + game.best
                    color: "#B8AEDB"
                    font.family: "Inter"
                    font.pixelSize: 16
                }
            }
        }

        // The stars.
        Repeater {
            id: starView
            model: ListModel { id: starModel }
            Item {
                required property real sx
                required property real sy
                required property bool gold
                x: sx - 14
                y: sy - 14
                width: 28
                height: 28
                Rectangle {
                    anchors.centerIn: parent
                    width: 26
                    height: 26
                    radius: 13
                    color: gold ? "#FFC94D" : "#9660F8"
                    opacity: 0.25
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    radius: 7
                    color: gold ? "#FFE08A" : "#CDB0FF"
                }
            }
        }

        // A short "+1" where a star was caught.
        Text {
            id: pop
            property real px: 0
            x: px - width / 2
            y: game.catcherY - 46
            color: "#FFE08A"
            font.family: "Inter"
            font.pixelSize: 18
            font.weight: Font.Bold
            opacity: 0
            NumberAnimation on opacity { id: popFade; from: 1; to: 0; duration: 600; running: false }
        }

        // The catcher: the ">_" of the Choutes Project logo.
        Rectangle {
            id: catcher
            x: game.catcherX - width / 2
            y: game.catcherY
            width: game.catcherWidth
            height: 18
            radius: 9
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#6A2DEB" }
                GradientStop { position: 1.0; color: "#B05AEA" }
            }
            Text {
                anchors.centerIn: parent
                text: ">_"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.Bold
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: (mouse) => game.catcherX = Math.max(game.catcherWidth / 2, Math.min(game.width - game.catcherWidth / 2, mouse.x))
            onPressed: (mouse) => { game.forceActiveFocus(); game.catcherX = mouse.x; }
        }
        Keys.onLeftPressed: game.keyDirection = -1
        Keys.onRightPressed: game.keyDirection = 1
        Keys.onReleased: (event) => {
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) game.keyDirection = 0;
        }

        function spawn() {
            starModel.append({ sx: 30 + Math.random() * (width - 60), sy: -20,
                               gold: Math.random() < 0.15, speed: 2.2 + Math.random() * 2.2 + Math.min(3, caught / 25) });
        }

        Timer {
            interval: 16
            repeat: true
            running: presentation.activatedInCalamares && game.width > 0
            property int ticks: 0
            onTriggered: {
                ticks++;
                if (game.keyDirection !== 0)
                    game.catcherX = Math.max(game.catcherWidth / 2, Math.min(game.width - game.catcherWidth / 2, game.catcherX + game.keyDirection * 9));
                if (ticks % 45 === 0 && starModel.count < 8) game.spawn();
                for (var i = starModel.count - 1; i >= 0; i--) {
                    var s = starModel.get(i);
                    var ny = s.sy + s.speed;
                    if (ny >= game.catcherY - 6 && ny <= game.catcherY + 18
                            && Math.abs(s.sx - game.catcherX) <= game.catcherWidth / 2 + 10) {
                        var points = s.gold ? 3 : 1;
                        game.score += points;
                        game.caught++;
                        if (game.score > game.best) game.best = game.score;
                        pop.text = "+" + points;
                        pop.px = s.sx;
                        popFade.restart();
                        starModel.remove(i);
                    } else if (ny > game.height + 20) {
                        starModel.remove(i);
                    } else {
                        starModel.setProperty(i, "sy", ny);
                    }
                }
            }
        }
    }
}
