/*
    ChoutesOS Setup, Network: the frame of the page with the page itself (network-body.qml) under the title.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    picture: "wifi"
    title: qsTr("Connect to the internet")
    subtitle: qsTr("Optional: ChoutesOS installs from this installation medium. A connection is used after the first start.")
    Loader {
        anchors.fill: parent
        source: "network-body.qml"
    }
}
