/*
    ChoutesOS installer slideshow, shown while the system is installed.

    Twelve slides. Each one fades in over the dark background while its artwork settles
    from a slight zoom; the label, title and text follow one after the other, and the
    artwork then drifts very slowly until the next slide. The counter and the line at the
    bottom show the position and the time until the next slide.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation

    readonly property int slideDuration: 8000

    // The slideshow view is white until something is drawn; fill it.
    Rectangle {
        anchors.fill: parent
        color: "#08060F"
    }

    Timer {
        id: advance
        interval: presentation.slideDuration
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    // A slide chosen by hand (click, arrow keys) gets its full time again.
    Connections {
        target: presentation
        function onCurrentSlideChanged() {
            advance.restart();
            progress.restart();
        }
    }

    component ChoutesSlide: Slide {
        id: slide
        property string image
        property string label
        property string heading
        property string text

        // Use the whole slideshow area instead of the default inner frame.
        x: 0
        y: 0
        width: parent.width
        height: parent.height
        clip: true

        Image {
            id: art
            anchors.fill: parent
            source: slide.image
            fillMode: Image.PreserveAspectCrop
            // The artwork is on the right; narrower views crop the empty left part.
            horizontalAlignment: Image.AlignRight
            transformOrigin: Item.Right
            asynchronous: true
            smooth: true
            mipmap: true
        }

        // Keeps the text readable on every screen size.
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#E607050C" }
                GradientStop { position: 0.32; color: "#9907050C" }
                GradientStop { position: 0.55; color: "#0007050C" }
            }
        }

        Column {
            id: copy
            anchors.left: parent.left
            anchors.leftMargin: Math.round(parent.width * 0.06)
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -Math.round(parent.height * 0.03)
            width: Math.min(Math.round(parent.width * 0.38), 560)
            spacing: 14

            Text {
                id: labelText
                text: slide.label
                color: "#A57CFF"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.Bold
                font.letterSpacing: 2.4
                transform: Translate { id: labelShift }
            }
            Text {
                id: headingText
                width: parent.width
                text: slide.heading
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: Math.max(26, Math.min(38, Math.round(slide.width / 46)))
                font.weight: Font.Bold
                wrapMode: Text.WordWrap
                lineHeight: 1.1
                transform: Translate { id: headingShift }
            }
            Rectangle {
                id: rule
                width: 48
                height: 3
                radius: 2
                color: "#9660F8"
            }
            Text {
                id: bodyText
                width: parent.width
                text: slide.text
                color: "#D0CCE0"
                font.family: "Inter"
                font.pixelSize: Math.max(14, Math.min(17, Math.round(slide.width / 100)))
                lineHeight: 1.35
                wrapMode: Text.WordWrap
                transform: Translate { id: bodyShift }
            }
        }

        onVisibleChanged: {
            if (visible) {
                enter.restart();
            } else {
                enter.stop();
            }
        }

        ParallelAnimation {
            id: enter
            // Artwork: fade in, settle from a slight zoom, then drift slowly.
            NumberAnimation { target: art; property: "opacity"; from: 0; to: 1; duration: 700; easing.type: Easing.OutCubic }
            SequentialAnimation {
                NumberAnimation { target: art; property: "scale"; from: 1.06; to: 1.0; duration: 1200; easing.type: Easing.OutCubic }
                NumberAnimation { target: art; property: "scale"; from: 1.0; to: 1.025; duration: 6800; easing.type: Easing.Linear }
            }
            // Text: label, title, rule and text rise into place one after the other.
            SequentialAnimation {
                PropertyAction { targets: [labelText, headingText, rule, bodyText]; property: "opacity"; value: 0 }
                PauseAnimation { duration: 180 }
                ParallelAnimation {
                    NumberAnimation { target: labelText; property: "opacity"; to: 1; duration: 450 }
                    NumberAnimation { target: labelShift; property: "y"; from: 14; to: 0; duration: 450; easing.type: Easing.OutCubic }
                }
                ParallelAnimation {
                    NumberAnimation { target: headingText; property: "opacity"; to: 1; duration: 500 }
                    NumberAnimation { target: headingShift; property: "y"; from: 18; to: 0; duration: 500; easing.type: Easing.OutCubic }
                }
                ParallelAnimation {
                    NumberAnimation { target: rule; property: "opacity"; to: 1; duration: 300 }
                    NumberAnimation { target: rule; property: "width"; from: 0; to: 48; duration: 400; easing.type: Easing.OutCubic }
                }
                ParallelAnimation {
                    NumberAnimation { target: bodyText; property: "opacity"; to: 1; duration: 500 }
                    NumberAnimation { target: bodyShift; property: "y"; from: 14; to: 0; duration: 500; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    ChoutesSlide {
        image: "slide-01-welcome.jpg"
        label: "WELCOME"
        heading: "Welcome to ChoutesOS"
        text: "ChoutesOS is being installed. Everything it needs is on this installation medium, so the installation takes a few minutes and needs no internet connection."
    }
    ChoutesSlide {
        image: "slide-02-desktop.jpg"
        label: "DESKTOP"
        heading: "A desktop of its own"
        text: "KDE Plasma with the ChoutesOS theme in dark and light, its own icons, cursor, and wallpapers, set up so that you can start right away."
    }
    ChoutesSlide {
        image: "slide-03-apps.jpg"
        label: "APPLICATIONS"
        heading: "Ready on the first start"
        text: "Spotify, ZapZap, Vesktop, the Helium browser, Steam, and the everyday KDE tools are installed together with the system."
    }
    ChoutesSlide {
        image: "slide-04-store.jpg"
        label: "APP STORE"
        heading: "Thousands of apps in the App Store"
        text: "The ChoutesOS App Store installs applications and games from Flathub, Arch Linux, and the AUR in a few clicks, and keeps them up to date."
    }
    ChoutesSlide {
        image: "slide-05-gaming.jpg"
        label: "GAMING"
        heading: "Made for gaming"
        text: "Steam with Proton, GameMode, MangoHud, and Gamescope are ready, so Windows games run without extra setup."
    }
    ChoutesSlide {
        image: "slide-06-launchers.jpg"
        label: "GAMES"
        heading: "Every kind of game"
        text: "Faugus Launcher for games from other stores, Prism Launcher for Minecraft, Sober for Roblox, and ProtonPlus for newer Proton versions."
    }
    ChoutesSlide {
        image: "slide-07-performance.jpg"
        label: "PERFORMANCE"
        heading: "Tuned for speed"
        text: "The XanMod kernel, compressed memory, an I/O scheduler for each disk, and kernel settings for games keep the system responsive."
    }
    ChoutesSlide {
        image: "slide-08-drivers.jpg"
        label: "DRIVERS"
        heading: "Drivers that just work"
        text: "Open-source drivers for AMD, Intel, and NVIDIA graphics are included. Driver Manager checks your hardware and installs what is still missing in one click."
    }
    ChoutesSlide {
        image: "slide-09-updates.jpg"
        label: "UPDATES"
        heading: "Always up to date"
        text: "The App Store checks for updates after you log in, installs ChoutesOS and Arch together as one system update, updates your applications, and recommends a restart. On Btrfs, a snapshot before every update lets you undo it."
    }
    ChoutesSlide {
        image: "slide-10-security.jpg"
        label: "SECURITY"
        heading: "Secure by default"
        text: "A firewall from the first start, signed packages for every update, and applications that run in their own sandbox."
    }
    ChoutesSlide {
        image: "slide-11-partner.jpg"
        label: "FRIENDS OF CHOUTESOS"
        heading: "LongVek MC"
        text: "LongVek MC is a friend of ChoutesOS. Visit longvekmc.ink."
    }
    ChoutesSlide {
        image: "slide-12-community.jpg"
        label: "COMMUNITY"
        heading: "Join the community"
        text: "Get help, report problems, and share your setup on the ChoutesOS Discord server. News and guides are on choutes.com."
    }

    // Position and time until the next slide.
    Row {
        anchors.left: parent.left
        anchors.leftMargin: Math.round(parent.width * 0.06)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(parent.height * 0.07)
        spacing: 14
        z: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: String(presentation.currentSlide + 1).padStart(2, "0") + " / "
                  + String(presentation.slides.length).padStart(2, "0")
            color: "#B4AFC8"
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.DemiBold
            font.letterSpacing: 1
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 140
            height: 3
            radius: 2
            color: "#33FFFFFF"
            Rectangle {
                id: progressFill
                height: parent.height
                radius: 2
                color: "#9660F8"
                NumberAnimation on width {
                    id: progress
                    from: 0
                    to: 140
                    duration: presentation.slideDuration
                    running: presentation.activatedInCalamares
                }
            }
        }
    }

    // Slide position indicator.
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: Math.round(parent.width * 0.04)
        anchors.bottomMargin: Math.round(parent.height * 0.07)
        spacing: 6
        z: 10

        Repeater {
            model: presentation.slides.length
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: index === presentation.currentSlide ? 22 : 6
                height: 6
                radius: 3
                color: index === presentation.currentSlide ? "#9660F8" : "#4DFFFFFF"
                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 300 } }
            }
        }
    }

    function onActivate() {
        advance.restart();
        progress.restart();
    }
    function onLeave() {
        advance.stop();
        progress.stop();
    }
}
