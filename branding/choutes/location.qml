/*
    ChoutesOS Setup, location page: the frame of the page with the page itself (location-body.qml) under the title.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    picture: "clock"
    title: qsTr("Where are you?")
    subtitle: qsTr("This sets the clock, the language of the system, and how dates and numbers are written.")
    Loader {
        anchors.fill: parent
        source: "location-body.qml"
    }
}
