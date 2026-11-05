/*
    ChoutesOS installer slideshow.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Timer {
        interval: 9000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    component ChoutesSlide: Slide {
        id: slide
        property string image
        property string title
        property string body

        Image {
            anchors.fill: parent
            source: slide.image
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#00000000" }
                GradientStop { position: 0.45; color: "#33000000" }
                GradientStop { position: 1.0; color: "#E6000000" }
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Math.round(parent.width * 0.06)
            spacing: 12

            Rectangle {
                width: 44
                height: 4
                radius: 2
                color: "#9660F8"
            }
            Text {
                width: parent.width
                text: slide.title
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 30
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: Math.min(parent.width, 620)
                text: slide.body
                color: "#D9D6E6"
                font.family: "Inter"
                font.pixelSize: 16
                lineHeight: 1.25
                wrapMode: Text.WordWrap
            }
        }
    }

    ChoutesSlide {
        image: "slide-welcome.jpg"
        title: "Welcome to ChoutesOS"
        body: "ChoutesOS is being installed. Everything it needs is on this installation medium, so the installation does not depend on an internet connection."
    }

    ChoutesSlide {
        image: "slide-apps.jpg"
        title: "Your applications are ready"
        body: "Spotify, ZapZap, Faugus Launcher, ProtonUp-Qt, Mission Center and more are installed together with the system. Bazaar, the ChoutesOS app store, finds and updates thousands of Flatpak applications."
    }

    ChoutesSlide {
        image: "slide-gaming.jpg"
        title: "Made for gaming"
        body: "Steam, Wine, GameMode, MangoHud and Gamescope run on the XanMod kernel, with Vulkan drivers for AMD and Intel graphics."
    }

    ChoutesSlide {
        image: "slide-updates.jpg"
        title: "Updates you can undo"
        body: "On Btrfs, ChoutesOS saves a snapshot before and after every system update. Btrfs Assistant restores an earlier state in a few clicks."
    }

    ChoutesSlide {
        image: "slide-community.jpg"
        title: "Join the community"
        body: "Visit choutes.com and the ChoutesOS Discord server for help, news, and to share your setup."
    }

    function onActivate() { }
    function onLeave() { }
}
