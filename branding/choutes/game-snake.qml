/*
    Choutes Project installer game: Snake. Steer with the arrow keys (or click left or right of the
    head to turn); eat the dots and grow. Running into yourself or a wall starts again.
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

    readonly property int cols: 28
    readonly property int rows: 16
    readonly property real cell: Math.min(width / cols, height / rows)
    readonly property real ox: (width - cell * cols) / 2
    readonly property real oy: (height - cell * rows) / 2
    property var body: [{x: 6, y: 8}, {x: 5, y: 8}, {x: 4, y: 8}]
    property var food: ({x: 16, y: 8})
    property int dx: 1
    property int dy: 0
    property int ndx: 1
    property int ndy: 0

    function restart() {
        body = [{x: 6, y: 8}, {x: 5, y: 8}, {x: 4, y: 8}]; dx = 1; dy = 0; ndx = 1; ndy = 0; score = 0; place();
    }
    function place() {
        while (true) {
            var f = {x: Math.floor(Math.random() * cols), y: Math.floor(Math.random() * rows)}, free = true;
            for (var i = 0; i < body.length; i++) if (body[i].x === f.x && body[i].y === f.y) free = false;
            if (free) { food = f; return; }
        }
    }
    function turn(x, y) { if (x !== -dx || y !== -dy) { ndx = x; ndy = y; } }

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            var c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.fillStyle = "#120B2A"; c.fillRect(g.ox, g.oy, g.cell * g.cols, g.cell * g.rows);
            c.strokeStyle = "#3A2A6E"; c.lineWidth = 2; c.strokeRect(g.ox, g.oy, g.cell * g.cols, g.cell * g.rows);
            c.fillStyle = "#FFC94D";
            c.beginPath(); c.arc(g.ox + (g.food.x + 0.5) * g.cell, g.oy + (g.food.y + 0.5) * g.cell, g.cell * 0.35, 0, Math.PI * 2); c.fill();
            for (var i = g.body.length - 1; i >= 0; i--) {
                c.fillStyle = i === 0 ? "#CDB0FF" : (i % 2 ? "#7C46F3" : "#9660F8");
                c.fillRect(g.ox + g.body[i].x * g.cell + 2, g.oy + g.body[i].y * g.cell + 2, g.cell - 4, g.cell - 4);
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: (mouse) => {
            g.forceActiveFocus();
            var hx = g.ox + (g.body[0].x + 0.5) * g.cell, hy = g.oy + (g.body[0].y + 0.5) * g.cell;
            if (g.dx !== 0) g.turn(0, mouse.y < hy ? -1 : 1); else g.turn(mouse.x < hx ? -1 : 1, 0);
        }
    }
    Keys.onLeftPressed: turn(-1, 0)
    Keys.onRightPressed: turn(1, 0)
    Keys.onUpPressed: turn(0, -1)
    Keys.onDownPressed: turn(0, 1)

    Timer {
        interval: Math.max(70, 130 - g.score * 2)
        repeat: true
        running: g.running && g.width > 0
        onTriggered: {
            g.dx = g.ndx; g.dy = g.ndy;
            var h = {x: g.body[0].x + g.dx, y: g.body[0].y + g.dy};
            var dead = h.x < 0 || h.y < 0 || h.x >= g.cols || h.y >= g.rows;
            for (var i = 0; i < g.body.length - 1 && !dead; i++) if (g.body[i].x === h.x && g.body[i].y === h.y) dead = true;
            if (dead) { g.sound("over"); g.restart(); canvas.requestPaint(); return; }
            var b = [h].concat(g.body);
            if (h.x === g.food.x && h.y === g.food.y) { g.score++; g.sound("eat"); g.body = b; g.place(); }
            else { b.pop(); g.body = b; }
            if (g.score > g.best) g.best = g.score;
            canvas.requestPaint();
        }
    }
}
