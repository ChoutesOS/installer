/*
    ChoutesOS Setup, network page (pack 321, in the ChoutesOS 27 design): the card of ChoutesOS Setup
    with the page itself (network-body.qml) on the right.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    picture: "wifi"
    leftShare: 0.30
    Loader {
        anchors.fill: parent
        source: "network-body.qml"
    }
}
