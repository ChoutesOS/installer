/*
    Choutes Project installer: what is shown while the system is installed. No games and no
    pictures: slow purple waves (as on the login screen, drawn here), the steps of the installation
    with the one that runs now, what the installer is doing at this moment, and short tips in text.
    Light for older computers: the waves are drawn once and only slide; one timer for the tips.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import QtCore
import calamares.slideshow 1.0

Presentation {
    id: presentation

    // Waves: each layer is drawn once, twice as wide as the screen, and slides to the left;
    // after one screen width it is the same picture again (no jump).
    component WaveLayer: Canvas {
        id: layer
        property real baseY: 0.6
        property real amplitude: 30
        property int cycles: 2
        property int lines: 6
        property color tint: "#9660F8"
        property int duration: 40000
        // Inline components do not see the ids of this file: the size and state are passed in.
        property real viewWidth: 0
        property real viewHeight: 0
        property bool active: false
        function rgba(a) {
            return "rgba(" + Math.round(tint.r * 255) + "," + Math.round(tint.g * 255) + "," + Math.round(tint.b * 255) + "," + a + ")";
        }
        // Only the lower part of the screen (less to draw on older computers).
        width: viewWidth * 2
        y: viewHeight * 0.45
        height: viewHeight * 0.55
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var w = width / 2;
            var base = layer.viewHeight * layer.baseY - layer.y;
            for (var i = 0; i < layer.lines; i++) {
                ctx.beginPath();
                var phase = i * 0.35;
                var amp = layer.amplitude * (1 - i * 0.06);
                var off = i * 7;
                for (var x = 0; x <= width; x += 8) {
                    var t = x / w * Math.PI * 2 * layer.cycles;
                    var yy = base + off + Math.sin(t + phase) * amp + Math.sin(t * 2 + phase * 2) * amp * 0.25;
                    if (x === 0) ctx.moveTo(x, yy); else ctx.lineTo(x, yy);
                }
                ctx.strokeStyle = layer.rgba(0.10 + 0.05 * (layer.lines - i) / layer.lines);
                ctx.lineWidth = 1.5;
                ctx.stroke();
            }
            // A soft band under the first line.
            ctx.beginPath();
            for (var x2 = 0; x2 <= width; x2 += 8) {
                var t2 = x2 / w * Math.PI * 2 * layer.cycles;
                var y2 = base + Math.sin(t2) * layer.amplitude + Math.sin(t2 * 2) * layer.amplitude * 0.25;
                if (x2 === 0) ctx.moveTo(x2, y2); else ctx.lineTo(x2, y2);
            }
            ctx.lineTo(width, height);
            ctx.lineTo(0, height);
            ctx.closePath();
            ctx.fillStyle = layer.rgba(0.06);
            ctx.fill();
        }
        NumberAnimation on x {
            running: layer.active && layer.viewWidth > 0
            from: 0
            to: -layer.viewWidth
            duration: layer.duration
            loops: Animation.Infinite
        }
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
            triggeredOnStart: true
            onTriggered: { progress.sync(); slide.status = String(progress.value("status", "")); }
        }
        // The step of the installation that runs now (from the status text).
        readonly property int stage: {
            var s = slide.status.toLowerCase();
            if (s === "") return 0;
            if (s.indexOf("application") >= 0 || s.indexOf("flathub") >= 0) return 3;
            if (s.indexOf("kernel") >= 0) return 2;
            return 1;
        }
        readonly property var steps: [
            { title: "Copying Choutes Project", text: "The system goes onto your disk." },
            { title: "Getting the newest updates", text: "Fixes and improvements from today." },
            { title: "The kernel for this computer", text: "Chosen for your processor." },
            { title: "Your applications", text: "The main ones from the medium, the others from Flathub." }
        ]

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#120B2A" }
                GradientStop { position: 1.0; color: "#08060F" }
            }
        }

        // Soft light that breathes slowly behind everything.
        Rectangle {
            id: glow
            width: slide.width * 0.9
            height: width
            radius: width / 2
            x: slide.width * 0.45
            y: -height * 0.45
            opacity: 0.18
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#7C46F3" }
                GradientStop { position: 1.0; color: "transparent" }
            }
            SequentialAnimation on opacity {
                running: presentation.activatedInCalamares
                loops: Animation.Infinite
                NumberAnimation { to: 0.30; duration: 6000; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.14; duration: 6000; easing.type: Easing.InOutSine }
            }
        }

        WaveLayer { baseY: 0.70; amplitude: 34; cycles: 1; lines: 7; tint: "#7C46F3"; duration: 52000; viewWidth: slide.width; viewHeight: slide.height; active: presentation.activatedInCalamares }
        WaveLayer { baseY: 0.78; amplitude: 26; cycles: 2; lines: 6; tint: "#9660F8"; duration: 38000; viewWidth: slide.width; viewHeight: slide.height; active: presentation.activatedInCalamares }
        WaveLayer { baseY: 0.86; amplitude: 18; cycles: 3; lines: 5; tint: "#CDB0FF"; duration: 30000; viewWidth: slide.width; viewHeight: slide.height; active: presentation.activatedInCalamares }

        // Heading and what happens now.
        Column {
            x: 40
            y: 32
            width: slide.width - 80
            spacing: 8
            Text {
                text: "Choutes Project is being installed"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 26
                font.weight: Font.Bold
            }
            Text {
                width: parent.width
                text: slide.status !== "" ? slide.status : "Sit back: everything is set up for you."
                color: "#CDB0FF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
        }

        // The steps of the installation.
        Column {
            id: stepList
            x: 40
            y: 120
            spacing: 14
            Repeater {
                model: slide.steps.length
                Row {
                    id: stepRow
                    required property int index
                    readonly property bool finished: index < slide.stage
                    readonly property bool current: index === slide.stage
                    spacing: 14
                    Item {
                        width: 30
                        height: 30
                        // Ring of the step that runs now, breathing.
                        Rectangle {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            radius: 15
                            color: "transparent"
                            border.width: 2
                            border.color: "#9660F8"
                            visible: stepRow.current
                            SequentialAnimation on scale {
                                running: stepRow.current && presentation.activatedInCalamares
                                loops: Animation.Infinite
                                NumberAnimation { to: 1.18; duration: 900; easing.type: Easing.InOutSine }
                                NumberAnimation { to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                            }
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: stepRow.current ? 14 : 22
                            height: width
                            radius: width / 2
                            color: stepRow.finished ? "#7C46F3" : (stepRow.current ? "#9660F8" : "transparent")
                            border.width: stepRow.finished || stepRow.current ? 0 : 2
                            border.color: Qt.rgba(1, 1, 1, 0.22)
                            // A check mark on a finished step.
                            Canvas {
                                anchors.fill: parent
                                visible: stepRow.finished
                                onPaint: {
                                    var c = getContext("2d");
                                    c.reset();
                                    c.strokeStyle = "#FFFFFF";
                                    c.lineWidth = 2;
                                    c.lineCap = "round";
                                    c.beginPath();
                                    c.moveTo(width * 0.28, height * 0.52);
                                    c.lineTo(width * 0.44, height * 0.68);
                                    c.lineTo(width * 0.74, height * 0.34);
                                    c.stroke();
                                }
                            }
                        }
                    }
                    Column {
                        spacing: 2
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            text: slide.steps[stepRow.index].title
                            color: stepRow.current ? "#FFFFFF" : (stepRow.finished ? "#B8AEDB" : Qt.rgba(1, 1, 1, 0.45))
                            font.family: "Inter"
                            font.pixelSize: 15
                            font.weight: stepRow.current ? Font.Bold : Font.DemiBold
                        }
                        Text {
                            text: slide.steps[stepRow.index].text
                            color: Qt.rgba(1, 1, 1, stepRow.current ? 0.70 : 0.40)
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }

        // Short tips in text, one at a time.
        property int tip: 0
        readonly property var tips: [
            "Software keeps Choutes Project and your applications up to date, in one place.",
            "Restore Points: if an update goes wrong, go back to how your system was before.",
            "Game Center keeps your games and game launchers together.",
            "Windows App Support runs many Windows programs on Choutes Project.",
            "System Health checks your computer and explains in plain words what helps.",
            "Kernel Manager shows which kernel you use and lets you switch.",
            "Need a quiet week? Updates can be paused for up to a month."
        ]
        Timer {
            interval: 9000
            repeat: true
            running: presentation.activatedInCalamares
            onTriggered: tipFade.restart()
        }
        SequentialAnimation {
            id: tipFade
            NumberAnimation { target: tipBox; property: "opacity"; to: 0; duration: 400 }
            ScriptAction { script: slide.tip = (slide.tip + 1) % slide.tips.length }
            NumberAnimation { target: tipBox; property: "opacity"; to: 1; duration: 400 }
        }
        Rectangle {
            id: tipBox
            x: 40
            y: Math.max(stepList.y + stepList.height + 28, slide.height * 0.55 - height)
            width: Math.min(slide.width - 80, tipText.contentWidth + 40)
            height: tipText.implicitHeight + 26
            radius: 14
            color: Qt.rgba(0.08, 0.07, 0.12, 0.72)
            border.width: 1
            border.color: "#2E2843"
            Text {
                id: tipText
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                width: slide.width - 120
                text: slide.tips[slide.tip]
                color: "#EEECF6"
                font.family: "Inter"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }
        }
    }
}
