import QtQuick 2.0
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Timer {
        interval: 9000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0B0B10"
        }
        Column {
            anchors.centerIn: parent
            spacing: 20
            Image {
                source: "logo.png"
                width: 88
                height: 88
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Welcome to ChoutesOS"
                color: "#FFFFFF"
                font.pixelSize: 28
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "A clean KDE Plasma desktop built for gaming and everyday use, on top of Arch Linux."
                color: "#B8B8C8"
                font.pixelSize: 16
                width: 540
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0B0B10"
        }
        Column {
            anchors.centerIn: parent
            spacing: 20
            Image {
                source: "logo.png"
                width: 88
                height: 88
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Ready for games"
                color: "#FFFFFF"
                font.pixelSize: 28
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Steam, Wine, GameMode, MangoHud and Gamescope are included, with Vulkan drivers for AMD and Intel graphics."
                color: "#B8B8C8"
                font.pixelSize: 16
                width: 540
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0B0B10"
        }
        Column {
            anchors.centerIn: parent
            spacing: 20
            Image {
                source: "logo.png"
                width: 88
                height: 88
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Get more apps"
                color: "#FFFFFF"
                font.pixelSize: 28
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Bazaar gives you access to thousands of applications from Flathub. Open it from the application menu."
                color: "#B8B8C8"
                font.pixelSize: 16
                width: 540
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#0B0B10"
        }
        Column {
            anchors.centerIn: parent
            spacing: 20
            Image {
                source: "logo.png"
                width: 88
                height: 88
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Join the community"
                color: "#FFFFFF"
                font.pixelSize: 28
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Ask questions on Discord or GitHub Discussions, and learn more at choutes.com."
                color: "#B8B8C8"
                font.pixelSize: 16
                width: 540
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
