/*
    Choutes Project installer slideshow, shown while the system is installed.

    Fifteen slides: screenshots of Choutes Project and of games played on it. Each one fades in
    over the dark background while its artwork settles from a slight zoom; the label, title
    and text follow one after the other, and the artwork then drifts very slowly until the
    next slide. The counter and the line at the bottom show the position and the time until
    the next slide.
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
        heading: "Welcome to Choutes Project"
        text: "Choutes Project is being installed. Everything it needs is on this installation medium, so the installation takes a few minutes and needs no internet connection."
    }
    ChoutesSlide {
        image: "slide-02-desktop.jpg"
        label: "DESKTOP"
        heading: "A desktop of its own"
        text: "The Choutes Project desktop with its own theme, its own icons, cursor, sounds, and wallpapers, and the applications you use every day one click away."
    }
    ChoutesSlide {
        image: "slide-03-themes.jpg"
        label: "YOUR STYLE"
        heading: "Light, dark, or both"
        text: "Choose the light or the dark theme, or let the desktop switch between them by itself during the day. The Choutes Project applications follow your choice and your accent colour."
    }
    ChoutesSlide {
        image: "slide-04-store.jpg"
        label: "CHOUTESOS STORE"
        heading: "Thousands of apps in Software"
        text: "Software installs applications and games from Flathub and the AUR in a few clicks, shows who makes them, and keeps them up to date."
    }
    ChoutesSlide {
        image: "slide-05-gaming.jpg"
        label: "GAMING"
        heading: "Made for gaming"
        text: "Steam with Proton, GameMode, MangoHud, and Gamescope are ready from the first start, so your games run without extra setup."
    }
    ChoutesSlide {
        image: "slide-06-windows-games.jpg"
        label: "WINDOWS GAMES"
        heading: "Your Windows games, ready to play"
        text: "Proton and Wine run most Windows games from Steam and other stores. Faugus Launcher adds games from outside Steam in a few clicks."
    }
    ChoutesSlide {
        image: "slide-07-games.jpg"
        label: "EVERY GAME"
        heading: "Every kind of game"
        text: "Sober for Roblox, Prism Launcher for Minecraft, and ProtonPlus for newer Proton versions are installed together with the system."
    }
    ChoutesSlide {
        image: "slide-08-performance.jpg"
        label: "PERFORMANCE"
        heading: "Tuned for speed"
        text: "The XanMod kernel, compressed memory, an I/O scheduler for each disk, and kernel settings for games keep the system fast and responsive."
    }
    ChoutesSlide {
        image: "slide-09-system.jpg"
        label: "UNDER THE HOOD"
        heading: "A modern base"
        text: "A modern desktop on Wayland, the Btrfs file system, and the newest drivers, on a fast rolling-release base that is always up to date."
    }
    ChoutesSlide {
        image: "slide-10-memory.jpg"
        label: "LIGHTWEIGHT"
        heading: "Light on your computer"
        text: "After you log in, Choutes Project uses about 1 GB of memory, so it runs well with 4 GB and leaves the rest to your games and applications."
    }
    ChoutesSlide {
        image: "slide-11-drivers.jpg"
        label: "DRIVERS"
        heading: "Drivers that just work"
        text: "Open-source drivers for AMD, Intel, and NVIDIA graphics are included. Driver Manager checks your hardware and installs what is still missing in one click."
    }
    ChoutesSlide {
        image: "slide-12-updates.jpg"
        label: "UPDATES"
        heading: "Always up to date"
        text: "Software checks for updates in the background and tells you when updates or a new version of Choutes Project are ready. One click and one password install everything; on Btrfs, a snapshot before every update lets you undo it."
    }
    ChoutesSlide {
        image: "slide-13-login.jpg"
        label: "LOGIN SCREEN"
        heading: "A login screen of its own"
        text: "Your accounts with their pictures, a clock in your format, and the light or dark colours and accent colour you choose, on every screen size."
    }
    ChoutesSlide {
        image: "slide-14-security.jpg"
        label: "SECURITY"
        heading: "Secure by default"
        text: "A firewall from the first start, signed packages for every update, and applications that run in their own sandbox."
    }
    ChoutesSlide {
        image: "slide-15-community.jpg"
        label: "COMMUNITY"
        heading: "Join the community"
        text: "Get help, report problems, and share your setup on the Choutes Project Discord server. Guides and downloads are on choutes.com."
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
