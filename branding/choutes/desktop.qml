/*
    ChoutesOS Setup, Desktop (notesqml@desktop). The theme of the new user, dark or light, shown as the real
    desktop: the wallpaper of that theme (Choutes Night, Choutes Day), a window and the three islands of the
    taskbar. Kept in /run/choutes-installer.conf ("theme"); the installer writes it to the new system, where
    the first desktop start reads it. It can be changed later in Settings > Personalization.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtCore

SetupPage {
    id: page
    picture: "palette"
    title: qsTr("Choose your look")
    subtitle: qsTr("Dark or light. You can change it any time in Settings > Personalization.")

    Settings {
        id: shared
        location: "file:///run/choutes-installer.conf"
    }
    property string theme: String(shared.value("theme", "dark"))
    function save() {
        shared.setValue("desktopStyle", "islands");
        shared.setValue("theme", page.theme);
        shared.sync();
    }
    Component.onCompleted: save()

    component ThemeCard: Rectangle {
        id: card
        property string key
        property string label
        property string detail
        property string wallpaper
        property bool light: false
        readonly property bool chosen: page.theme === key
        radius: 18
        color: chosen ? "#17122A" : "#121219"
        border.width: chosen ? 2 : 1
        border.color: chosen ? "#8B5CF6" : (area.containsMouse ? "#34343F" : "#1F1F2A")
        Behavior on border.color { ColorAnimation { duration: 120 } }

        // The desktop of this theme.
        Rectangle {
            id: screen
            x: 16
            y: 16
            width: parent.width - 32
            height: parent.height - 104
            radius: 12
            clip: true
            color: card.light ? "#E9E6F5" : "#0B0A13"
            Image {
                anchors.fill: parent
                source: card.wallpaper
                sourceSize.width: 960
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
            }
            // A window.
            Rectangle {
                x: parent.width * 0.16
                y: parent.height * 0.13
                width: parent.width * 0.52
                height: parent.height * 0.56
                radius: 8
                color: card.light ? "#FFFFFF" : "#16161E"
                border.width: 1
                border.color: card.light ? "#DDDAE8" : "#2A2A36"
                Rectangle { x: 10; y: 10; width: parent.width * 0.26; height: parent.height - 20; radius: 5; color: card.light ? "#F3F1F9" : "#1E1E28" }
                Rectangle { x: parent.width * 0.26 + 20; y: 12; width: parent.width * 0.4; height: 8; radius: 4; color: card.light ? "#2A2640" : "#E8E8F0" }
                Repeater {
                    model: 3
                    Rectangle {
                        x: parent.width * 0.26 + 20
                        y: 32 + index * (parent.height - 44) / 3
                        width: parent.width * 0.74 - 30
                        height: (parent.height - 44) / 3 - 8
                        radius: 5
                        color: card.light ? "#F3F1F9" : "#1E1E28"
                        Rectangle { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 14; height: 14; radius: 4; color: "#8B5CF6"; opacity: 0.9 }
                    }
                }
            }
            // The three islands of the taskbar.
            Row {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                Rectangle {
                    width: 66; height: 18; radius: 9
                    color: card.light ? "#F7F6FB" : "#17171F"
                    opacity: 0.95
                    Rectangle { x: 5; anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; radius: 5; color: "#8B5CF6" }
                    Rectangle { x: 20; anchors.verticalCenter: parent.verticalCenter; width: 40; height: 8; radius: 4; color: card.light ? "#E2DFEC" : "#24242F" }
                }
                Item { width: (parent.width - 66 - 98 - 62) / 2; height: 1 }
                Rectangle {
                    width: 98; height: 18; radius: 9
                    color: card.light ? "#F7F6FB" : "#17171F"
                    opacity: 0.95
                    Row {
                        anchors.centerIn: parent
                        spacing: 4
                        Repeater {
                            model: ["#60A5FA", "#8B5CF6", "#F472B6", "#34D399", "#FBBF24", "#A78BFA"]
                            Rectangle { width: 10; height: 10; radius: 3; color: modelData }
                        }
                    }
                }
                Item { width: (parent.width - 66 - 98 - 62) / 2; height: 1 }
                Rectangle {
                    width: 62; height: 18; radius: 9
                    color: card.light ? "#F7F6FB" : "#17171F"
                    opacity: 0.95
                    Rectangle { anchors.right: parent.right; anchors.rightMargin: 7; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 6; radius: 3; color: card.light ? "#2A2640" : "#E8E8F0" }
                    Rectangle { x: 7; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 6; radius: 3; color: card.light ? "#C9C5D8" : "#4A4A5A" }
                }
            }
        }

        // The tick of the choice, as on choutes.com.
        Rectangle {
            id: tick
            x: 24
            anchors.top: screen.bottom
            anchors.topMargin: 24
            width: 26
            height: 26
            radius: 13
            color: card.chosen ? "#8B5CF6" : "transparent"
            border.width: card.chosen ? 0 : 2
            border.color: "#3A3A48"
            Glyph { anchors.centerIn: parent; visible: card.chosen; width: 14; height: 14; kind: "check"; stroke: 2.8; tint: "#FFFFFF" }
        }
        Column {
            anchors.left: tick.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: tick.verticalCenter
            spacing: 2
            Text { text: card.label; color: "#F3F3F7"; font.family: "Poppins"; font.pixelSize: 18; font.weight: Font.DemiBold }
            Text { width: parent.width; text: card.detail; color: "#A2A2B3"; font.family: "Inter"; font.pixelSize: 13; elide: Text.ElideRight }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { page.theme = card.key; page.save(); }
        }
    }

    Row {
        id: cards
        anchors.fill: parent
        spacing: 20
        readonly property real cardH: Math.min(height, (width - spacing) / 2 * 0.62 + 104)
        ThemeCard {
            width: (cards.width - cards.spacing) / 2
            height: cards.cardH
            key: "dark"
            label: qsTr("Dark")
            detail: qsTr("Choutes Night: dark windows, menus and taskbar.")
            wallpaper: "file:///usr/share/wallpapers/Choutes-Night/contents/images/1920x1080.png"
        }
        ThemeCard {
            width: (cards.width - cards.spacing) / 2
            height: cards.cardH
            key: "light"
            light: true
            label: qsTr("Light")
            detail: qsTr("Choutes Day: light windows, menus and taskbar.")
            wallpaper: "file:///usr/share/wallpapers/Choutes-Day/contents/images/1920x1080.png"
        }
    }
}
