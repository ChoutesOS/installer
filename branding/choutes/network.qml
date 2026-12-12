/*
    ChoutesOS Setup, Network: the frame of the page with the page itself (network-body.qml) under the title.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    picture: "wifi"
    title: qsTr("Connect to the internet")
    subtitle: qsTr("Online, ChoutesOS is installed with the newest updates. Offline works too.")
    Loader {
        anchors.fill: parent
        source: "network-body.qml"
    }
}
