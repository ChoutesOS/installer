/*
    ChoutesOS Setup, Desktop (notesqml@desktop; pack 321, in the ChoutesOS 27 design). Two real
    choices for the new user: the taskbar (Windows 11 style, centred; or Windows 10 style, on the left) and
    the theme (dark or light). Kept in /run/choutes-installer.conf; online-update.sh writes them to
    /etc/xdg/choutesrc on the new system, where the first desktop start reads them. Both can be changed later
    in Settings > Personalization.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtCore

SetupPage {
    id: page
    picture: "desktop"
    title: qsTr("Your desktop")
    subtitle: qsTr("Choose how the taskbar and windows look. You can change both later in Settings > Personalization.")

    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }
    property string style: String(shared.value("desktopStyle", "win11"))
    property string theme: String(shared.value("theme", "dark"))
    function save() {
        shared.setValue("desktopStyle", page.style);
        shared.setValue("theme", page.theme);
        shared.sync();
    }
    Component.onCompleted: save()

    component Choice: Rectangle {
        id: choice
        property string label
        property string detail
        property bool chosen: false
        property bool light: false
        property bool centred: true
        signal picked()
        width: 230
        height: 196
        radius: 8
        color: chosen ? "#2D2148" : "#24222D"
        border.width: chosen ? 2 : 1
        border.color: chosen ? "#8B5CF6" : "#34323F"
        Rectangle {           // a small drawing of the desktop
            x: 12; y: 12
            width: parent.width - 24
            height: 104
            radius: 4
            color: choice.light ? "#E9E7F0" : "#121019"
            Rectangle {       // a window
                x: parent.width * 0.22; y: 14
                width: parent.width * 0.56; height: 56
                radius: 3
                color: choice.light ? "#FFFFFF" : "#26242F"
                border.width: 1
                border.color: choice.light ? "#C9C5D6" : "#3A3746"
            }
            Rectangle {       // the taskbar
                anchors.bottom: parent.bottom
                width: parent.width; height: 14
                color: choice.light ? "#F7F6FA" : "#1C1A23"
                Row {
                    x: choice.centred ? (parent.width - width) / 2 : 6
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Rectangle { width: 8; height: 8; radius: 2; color: "#8B5CF6" }
                    Rectangle { width: 28; height: 8; radius: 2; color: choice.light ? "#D9D6E2" : "#34323F" }
                    Repeater { model: 4; Rectangle { width: 8; height: 8; radius: 2; color: choice.light ? "#B9B4C8" : "#5E5A6E" } }
                }
            }
        }
        Text { x: 14; y: 126; text: choice.label; color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 13; font.weight: Font.DemiBold }
        Text { x: 14; y: 146; width: parent.width - 28; text: choice.detail; color: "#B6B2C4"; font.family: "Inter"; font.pixelSize: 11; wrapMode: Text.WordWrap }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: choice.picked() }
    }

    Column {
        width: parent.width
        spacing: 12
        Text { text: qsTr("Taskbar"); color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
        Row {
            spacing: 14
            Choice {
                label: qsTr("Windows 11 style"); detail: qsTr("The Start button and apps in the middle of the taskbar.")
                centred: true; light: page.theme === "light"; chosen: page.style === "win11"
                onPicked: { page.style = "win11"; page.save(); }
            }
            Choice {
                label: qsTr("Windows 10 style"); detail: qsTr("The Start button, search and apps on the left.")
                centred: false; light: page.theme === "light"; chosen: page.style === "win10"
                onPicked: { page.style = "win10"; page.save(); }
            }
        }
        Item { width: 1; height: 4 }
        Text { text: qsTr("Theme"); color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
        Row {
            spacing: 14
            Choice {
                label: qsTr("Dark"); detail: qsTr("ChoutesOS, easy on the eyes."); height: 170
                centred: page.style === "win11"; light: false; chosen: page.theme === "dark"
                onPicked: { page.theme = "dark"; page.save(); }
            }
            Choice {
                label: qsTr("Light"); detail: qsTr("ChoutesOS Light, bright and clear."); height: 170
                centred: page.style === "win11"; light: true; chosen: page.theme === "light"
                onPicked: { page.theme = "light"; page.save(); }
            }
        }
    }
}
