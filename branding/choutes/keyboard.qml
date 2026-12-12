/*
    ChoutesOS Setup, keyboard page: the frame of the page with the page itself (keyboard-body.qml) under the title.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

SetupPage {
    picture: "keyboard"
    title: qsTr("Keyboard")
    subtitle: qsTr("Choose how your keyboard types. Try it in the field below before you go on.")
    Loader {
        anchors.fill: parent
        source: "keyboard-body.qml"
    }
}
