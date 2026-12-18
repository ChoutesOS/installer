/*
    ChoutesOS Setup: line pictures drawn as vectors (no icon theme needed): globe, clock, keyboard, wifi, disk,
    user, shield, desktop, checklist, check, download, lock, cable, medium, warning, eye, eye-off, reveal, conceal, tools.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Canvas {
    id: g
    property string kind: "globe"
    property color tint: "#FFFFFF"
    property real stroke: 1.8
    width: 24
    height: 24
    antialiasing: true
    onKindChanged: requestPaint()
    onTintChanged: requestPaint()
    onWidthChanged: requestPaint()
    onPaint: {
        var c = getContext("2d");
        c.reset();
        c.scale(width / 24, height / 24);
        c.strokeStyle = tint;
        c.fillStyle = tint;
        c.lineWidth = stroke;
        c.lineCap = "round";
        c.lineJoin = "round";
        var k = kind;
        function line(pts) { c.beginPath(); c.moveTo(pts[0], pts[1]); for (var i = 2; i < pts.length; i += 2) c.lineTo(pts[i], pts[i + 1]); c.stroke(); }
        function circle(x, y, r, fill) { c.beginPath(); c.arc(x, y, r, 0, Math.PI * 2); if (fill) c.fill(); else c.stroke(); }
        function rrect(x, y, w, h, r) { c.beginPath(); c.roundedRect(x, y, w, h, r, r); c.stroke(); }
        if (k === "globe") {
            circle(12, 12, 9);
            line([3, 12, 21, 12]);
            c.beginPath(); c.ellipse(8.4, 3, 7.2, 18); c.stroke();
        } else if (k === "clock") {
            circle(12, 12, 9); line([12, 7, 12, 12, 15.2, 14]);
        } else if (k === "keyboard") {
            rrect(2.5, 6, 19, 12, 2);
            for (var i = 0; i < 5; i++) { circle(6 + i * 3.25, 9.6, 0.6, true); circle(6 + i * 3.25, 12.6, 0.6, true); }
            line([8, 15.4, 16, 15.4]);
        } else if (k === "wifi") {
            for (var j = 0; j < 3; j++) { c.beginPath(); c.arc(12, 19, 4.5 + j * 4.6, Math.PI * 1.22, Math.PI * 1.78); c.stroke(); }
            circle(12, 19, 1.3, true);
        } else if (k === "disk") {
            rrect(3, 4, 18, 7, 2); rrect(3, 13, 18, 7, 2); circle(7, 7.5, 0.9, true); circle(7, 16.5, 0.9, true);
        } else if (k === "user") {
            circle(12, 8, 4); c.beginPath(); c.moveTo(4.5, 20.5); c.bezierCurveTo(5.5, 16.5, 8.5, 14.5, 12, 14.5); c.bezierCurveTo(15.5, 14.5, 18.5, 16.5, 19.5, 20.5); c.stroke();
        } else if (k === "shield") {
            c.beginPath(); c.moveTo(12, 3); c.lineTo(5, 5.8); c.lineTo(5, 11.2); c.bezierCurveTo(5, 15.7, 8, 19.4, 12, 21); c.bezierCurveTo(16, 19.4, 19, 15.7, 19, 11.2); c.lineTo(19, 5.8); c.closePath(); c.stroke();
            line([8.8, 12.2, 11, 14.4, 15.4, 9.8]);
        } else if (k === "desktop") {
            rrect(3, 4, 18, 12.5, 2); line([8.5, 20, 15.5, 20]); line([12, 16.5, 12, 20]);
        } else if (k === "checklist") {
            rrect(5, 3.5, 14, 17, 2); line([8.5, 8.5, 9.6, 9.6, 11.5, 7.4]); line([13, 8.5, 16, 8.5]); line([8.5, 13, 9.6, 14.1, 11.5, 11.9]); line([13, 13, 16, 13]); line([9, 17, 16, 17]);
        } else if (k === "check") {
            line([5, 12.5, 9.6, 17, 19.2, 7.3]);
        } else if (k === "download") {
            line([12, 3.5, 12, 15]); line([7, 10.5, 12, 15.5, 17, 10.5]); line([4.5, 16.5, 4.5, 19.5, 19.5, 19.5, 19.5, 16.5]);
        } else if (k === "lock") {
            rrect(5, 10.5, 14, 10, 2); c.beginPath(); c.arc(12, 10.5, 4, Math.PI, 0); c.stroke();
        } else if (k === "cable") {
            rrect(7, 3, 10, 9, 2); line([10, 3, 10, 6]); line([14, 3, 14, 6]); c.beginPath(); c.moveTo(12, 12); c.lineTo(12, 15); c.quadraticCurveTo(12, 20, 17, 20); c.lineTo(21, 20); c.stroke();
        } else if (k === "medium") {
            rrect(6, 9, 12, 13, 2); c.beginPath(); c.rect(8.5, 3, 7, 6); c.stroke(); line([10.5, 5.5, 10.5, 6.5]); line([13.5, 5.5, 13.5, 6.5]);
        } else if (k === "warning") {
            c.beginPath(); c.moveTo(12, 3.5); c.lineTo(21, 19.5); c.lineTo(3, 19.5); c.closePath(); c.stroke(); line([12, 9.5, 12, 13.5]); circle(12, 16.6, 1.1, true);
        } else if (k === "eye" || k === "eye-off") {
            c.beginPath(); c.moveTo(2.5, 12); c.quadraticCurveTo(12, 3, 21.5, 12); c.quadraticCurveTo(12, 21, 2.5, 12); c.stroke(); circle(12, 12, 3);
            if (k === "eye-off") line([5, 19, 19, 5]);
        } else if (k === "reveal" || k === "conceal") {
            // Pack 338 (B19/B20): the ChoutesOS show/hide sign, drawn for ChoutesOS: the pill of the ChoutesOS logo with a
            // dot (show the password) or with a stroke through it (hide it). Not an eye picture of another project.
            rrect(2.5, 7, 19, 10, 5); circle(12, 12, 2.2, true);
            if (k === "conceal") line([4.5, 19.5, 19.5, 4.5]);
        } else if (k === "tools") {
            c.beginPath(); c.moveTo(14.5, 6.5); c.arc(17, 7, 3.6, Math.PI * 1.05, Math.PI * 2.75); c.stroke(); line([14.6, 9.4, 5, 19]);
        } else if (k === "sparkle") {
            c.beginPath(); c.moveTo(12, 3.5); c.quadraticCurveTo(12.6, 10, 18.5, 10); c.quadraticCurveTo(12.6, 10.6, 12, 16.5); c.quadraticCurveTo(11.4, 10.6, 5.5, 10); c.quadraticCurveTo(11.4, 10, 12, 3.5); c.stroke();
        } else if (k === "palette") {
            c.beginPath(); c.arc(12, 12, 9, Math.PI * 0.5, Math.PI * 2.2); c.stroke(); circle(8, 11, 1.1, true); circle(10.5, 7.5, 1.1, true); circle(14.8, 7.8, 1.1, true);
        }
    }
}
