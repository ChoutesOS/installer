/*
    ChoutesOS installer slideshow, shown while the system is installed.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation

    // The slideshow view is white until something is drawn; fill it.
    Rectangle {
        anchors.fill: parent
        color: "#0B0912"
    }

    Timer {
        interval: 9000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    component ChoutesSlide: Slide {
        id: slide
        property string image
        property string heading
        property string text

        // Use the whole slideshow area instead of the default inner frame.
        x: 0
        y: 0
        width: parent.width
        height: parent.height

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
                GradientStop { position: 0.40; color: "#1A0B0912" }
                GradientStop { position: 1.0; color: "#F20B0912" }
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Math.round(parent.width * 0.06)
            anchors.rightMargin: Math.round(parent.width * 0.06)
            anchors.bottomMargin: Math.round(parent.height * 0.09)
            spacing: 12

            Rectangle {
                width: 44
                height: 4
                radius: 2
                color: "#9660F8"
            }
            Text {
                width: parent.width
                text: slide.heading
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 30
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: Math.min(parent.width, 640)
                text: slide.text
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
        heading: "Welcome to ChoutesOS"
        text: "ChoutesOS is being installed. Everything it needs is on this installation medium, so the installation does not depend on an internet connection."
    }

    ChoutesSlide {
        image: "slide-apps.jpg"
        heading: "Your applications are ready"
        text: "Steam, Spotify, ZapZap, Faugus Launcher, ProtonPlus, Prism Launcher, Sober, and more are installed together with the system. Bazaar, the ChoutesOS app store, finds and updates thousands of Flatpak applications."
    }

    ChoutesSlide {
        image: "slide-gaming.jpg"
        heading: "Made for gaming"
        text: "Steam, Wine, GameMode, MangoHud and Gamescope run on the XanMod kernel, with Vulkan drivers for AMD and Intel graphics."
    }

    ChoutesSlide {
        image: "slide-updates.jpg"
        heading: "Updates you can undo"
        text: "On Btrfs, ChoutesOS saves a snapshot before and after every system update. Btrfs Assistant restores an earlier state in a few clicks."
    }

    ChoutesSlide {
        image: "slide-partner.jpg"
        heading: "Friends of ChoutesOS"
        text: "LongVek MC is a friend of the ChoutesOS project. Visit longvekmc.ink."
    }

    ChoutesSlide {
        image: "slide-community.jpg"
        heading: "Join the community"
        text: "Visit choutes.com and the ChoutesOS Discord server for help, news, and to share your setup."
    }

    // Slide position indicator.
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: Math.round(parent.width * 0.06)
        anchors.bottomMargin: Math.round(parent.height * 0.09) + 4
        spacing: 6
        z: 10

        Repeater {
            model: presentation.slides.length
            Rectangle {
                width: index === presentation.currentSlide ? 22 : 8
                height: 8
                radius: 4
                color: index === presentation.currentSlide ? "#9660F8" : "#55FFFFFF"
                Behavior on width { NumberAnimation { duration: 250 } }
            }
        }
    }

    function onActivate() { }
    function onLeave() { }
}
