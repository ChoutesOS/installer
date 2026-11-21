/*
    Choutes Project installer game: Bricks. Keep the ball up with the paddle (mouse or arrow keys)
    and clear the bricks; a lost ball simply comes back.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15

Item {
    id: g
    property bool running: false
    property int score: 0
    property int best: 0
    signal sound(string name)
    focus: true

    property real padX: width / 2
    readonly property real padW: Math.max(100, width * 0.13)
    property real bx: 0
    property real by: 0
    property real vx: 4
    property real vy: -5
    property var bricks: []
    property int keyDir: 0
    readonly property int bcols: 10
    readonly property real bw: (width - 80) / bcols
    readonly property real bh: 22

    function level() {
        var b = [];
        for (var r = 0; r < 5; r++) for (var c = 0; c < bcols; c++) b.push({ c: c, r: r, alive: true });
        bricks = b; serve();
    }
    function serve() { bx = padX; by = height - 80; vx = (Math.random() < 0.5 ? -1 : 1) * 4; vy = -5.5; }
    Component.onCompleted: level()
    onWidthChanged: if (bricks.length === 0 && width > 0) level()

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            var c = getContext("2d");
            c.clearRect(0, 0, width, height);
            var colors = ["#FB7185", "#FBBF24", "#34D399", "#60A5FA", "#A78BFA"];
            for (var i = 0; i < g.bricks.length; i++) {
                var k = g.bricks[i];
                if (!k.alive) continue;
                c.fillStyle = colors[k.r];
                c.fillRect(40 + k.c * g.bw + 3, 20 + k.r * (g.bh + 6), g.bw - 6, g.bh);
            }
            c.fillStyle = "#7C46F3"; c.fillRect(g.padX - g.padW / 2, height - 40, g.padW, 14);
            c.fillStyle = "#FFFFFF"; c.beginPath(); c.arc(g.bx, g.by, 9, 0, Math.PI * 2); c.fill();
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: (mouse) => g.padX = Math.max(g.padW / 2, Math.min(g.width - g.padW / 2, mouse.x))
        onPressed: g.forceActiveFocus()
    }
    Keys.onLeftPressed: keyDir = -1
    Keys.onRightPressed: keyDir = 1
    Keys.onReleased: (event) => { if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) keyDir = 0; }

    Timer {
        interval: 16
        repeat: true
        running: g.running && g.width > 0
        onTriggered: {
            if (g.keyDir !== 0) g.padX = Math.max(g.padW / 2, Math.min(g.width - g.padW / 2, g.padX + g.keyDir * 10));
            g.bx += g.vx; g.by += g.vy;
            if (g.bx < 9 || g.bx > g.width - 9) { g.vx = -g.vx; g.sound("bounce"); }
            if (g.by < 9) { g.vy = Math.abs(g.vy); g.sound("bounce"); }
            if (g.vy > 0 && g.by > g.height - 49 && g.by < g.height - 26 && Math.abs(g.bx - g.padX) < g.padW / 2 + 9) {
                g.vy = -Math.abs(g.vy); g.vx = (g.bx - g.padX) / (g.padW / 2) * 6; g.sound("bounce");
            }
            if (g.by > g.height + 20) { g.sound("over"); g.serve(); }
            var left = 0;
            for (var i = 0; i < g.bricks.length; i++) {
                var k = g.bricks[i];
                if (!k.alive) continue;
                var x = 40 + k.c * g.bw, y = 20 + k.r * (g.bh + 6);
                if (g.bx > x && g.bx < x + g.bw && g.by > y - 9 && g.by < y + g.bh + 9) {
                    k.alive = false; g.vy = -g.vy; g.score += 2; g.sound("brick");
                } else left++;
            }
            if (left === 0) g.level();
            if (g.score > g.best) g.best = g.score;
            canvas.requestPaint();
        }
    }
}
