/*
    Choutes Project installer: the sound effects of the games. Loaded on its own by show.qml, so
    the games still work (silently) when sound is not available.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import QtMultimedia

Item {
    function play(name) {
        var s = { coin: coin, eat: eat, bounce: bounce, brick: brick, click: click, crash: crash, over: over, start: start }[name];
        if (s) s.play();
    }
    SoundEffect { id: coin; source: Qt.resolvedUrl("sfx-coin.wav"); volume: 0.6 }
    SoundEffect { id: eat; source: Qt.resolvedUrl("sfx-eat.wav"); volume: 0.6 }
    SoundEffect { id: bounce; source: Qt.resolvedUrl("sfx-bounce.wav"); volume: 0.5 }
    SoundEffect { id: brick; source: Qt.resolvedUrl("sfx-brick.wav"); volume: 0.6 }
    SoundEffect { id: click; source: Qt.resolvedUrl("sfx-click.wav"); volume: 0.5 }
    SoundEffect { id: crash; source: Qt.resolvedUrl("sfx-crash.wav"); volume: 0.6 }
    SoundEffect { id: over; source: Qt.resolvedUrl("sfx-over.wav"); volume: 0.6 }
    SoundEffect { id: start; source: Qt.resolvedUrl("sfx-start.wav"); volume: 0.6 }
}
