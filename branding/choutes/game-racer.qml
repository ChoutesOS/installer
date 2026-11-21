/*
    Choutes Project installer game: Road Racer. Three lanes; change lanes with the arrow keys, the
    mouse, or a click; pass the other cars and pick up the coins. A crash only slows you down.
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

    property int lane: 1
    property real carX: 0
    property real speed: 6
    property real roadOffset: 0
    property var things: []          // {lane, y, coin}
    property int ticks: 0
    property int blink: 0
    readonly property real roadW: Math.min(width * 0.6, 520)
    readonly property real roadX: (width - roadW) / 2
    readonly property real laneW: roadW / 3
    function laneCenter(l) { return roadX + laneW * l + laneW / 2; }

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            var c = getContext("2d");
            c.clearRect(0, 0, width, height);
            // grass and road
            c.fillStyle = "#0E2A1A"; c.fillRect(0, 0, width, height);
            c.fillStyle = "#24203A"; c.fillRect(g.roadX, 0, g.roadW, height);
            c.fillStyle = "#9660F8"; c.fillRect(g.roadX - 6, 0, 6, height); c.fillRect(g.roadX + g.roadW, 0, 6, height);
            c.fillStyle = "#CDB0FF";
            for (var l = 1; l < 3; l++)
                for (var y = -60 + (g.roadOffset % 60); y < height; y += 60)
                    c.fillRect(g.roadX + g.laneW * l - 3, y, 6, 30);
            // coins and cars
            for (var i = 0; i < g.things.length; i++) {
                var t = g.things[i], x = g.laneCenter(t.lane);
                if (t.coin) {
                    c.fillStyle = "#FFC94D"; c.beginPath(); c.arc(x, t.y, 13, 0, Math.PI * 2); c.fill();
                    c.fillStyle = "#FFE08A"; c.beginPath(); c.arc(x, t.y, 7, 0, Math.PI * 2); c.fill();
                } else {
                    drawCar(c, x, t.y, t.color, false);
                }
            }
            if (g.blink % 6 < 3) drawCar(c, g.carX, height - 90, "#7C46F3", true);
        }
        function drawCar(c, x, y, color, own) {
            var w = Math.min(54, g.laneW * 0.55), h = w * 1.7;
            c.fillStyle = color; roundRect(c, x - w / 2, y - h / 2, w, h, 10); c.fill();
            c.fillStyle = "rgba(255,255,255,0.75)"; roundRect(c, x - w / 2 + 7, y - h / 2 + (own ? 10 : h * 0.55), w - 14, h * 0.25, 5); c.fill();
            c.fillStyle = "#0B0816";
            c.fillRect(x - w / 2 - 4, y - h / 3, 5, 14); c.fillRect(x + w / 2 - 1, y - h / 3, 5, 14);
            c.fillRect(x - w / 2 - 4, y + h / 5, 5, 14); c.fillRect(x + w / 2 - 1, y + h / 5, 5, 14);
        }
        function roundRect(c, x, y, w, h, r) {
            c.beginPath(); c.moveTo(x + r, y); c.lineTo(x + w - r, y); c.quadraticCurveTo(x + w, y, x + w, y + r);
            c.lineTo(x + w, y + h - r); c.quadraticCurveTo(x + w, y + h, x + w - r, y + h); c.lineTo(x + r, y + h);
            c.quadraticCurveTo(x, y + h, x, y + h - r); c.lineTo(x, y + r); c.quadraticCurveTo(x, y, x + r, y); c.closePath();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: (mouse) => { g.forceActiveFocus(); g.lane = mouse.x < g.roadX + g.laneW ? 0 : (mouse.x < g.roadX + g.laneW * 2 ? 1 : 2); }
    }
    Keys.onLeftPressed: if (lane > 0) lane--
    Keys.onRightPressed: if (lane < 2) lane++

    Timer {
        interval: 16
        repeat: true
        running: g.running && g.width > 0
        onTriggered: {
            g.ticks++;
            var target = g.laneCenter(g.lane);
            g.carX = g.carX === 0 ? target : g.carX + (target - g.carX) * 0.25;
            g.roadOffset += g.speed;
            if (g.blink > 0) g.blink--;
            var gap = Math.max(26, 60 - g.score / 4);
            if (g.ticks % Math.round(gap) === 0) {
                var colors = ["#FB7185", "#60A5FA", "#34D399", "#FBBF24", "#F472B6"];
                g.things.push({ lane: Math.floor(Math.random() * 3), y: -60, coin: Math.random() < 0.35,
                                color: colors[Math.floor(Math.random() * colors.length)] });
            }
            var carY = g.height - 90, keep = [];
            for (var i = 0; i < g.things.length; i++) {
                var t = g.things[i];
                t.y += g.speed * (t.coin ? 1 : 0.7);
                var hit = t.lane === g.lane && Math.abs(t.y - carY) < (t.coin ? 40 : 60);
                if (hit && t.coin) { g.score += 5; g.sound("coin"); continue; }
                if (hit && g.blink === 0) { g.blink = 60; g.speed = 5; g.sound("crash"); continue; }
                if (t.y > g.height + 80) { if (!t.coin) g.score += 1; continue; }
                keep.push(t);
            }
            g.things = keep;
            g.speed = Math.min(14, g.speed + 0.004);
            if (g.score > g.best) g.best = g.score;
            canvas.requestPaint();
        }
    }
}
