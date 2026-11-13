/*
    Choutes Project installer slideshow, shown while the system is installed.

    Eighteen slides: screenshots of Choutes Project and of games played on it. Each one fades in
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
        heading: "Make yourself at home"
        text: "Choutes Project is settling onto your computer. Sit back: this takes a few minutes, and the browser in the bar below keeps you company while you wait. After the first login, Welcome helps you set things up in a few steps."
    }
    ChoutesSlide {
        image: "slide-02-desktop.jpg"
        label: "DESKTOP"
        heading: "Familiar from the first click"
        text: "A clean desktop with a panel, a start menu, and your apps where you expect them, dressed in the Choutes Project look: icons, cursor, sounds, and wallpapers."
    }
    ChoutesSlide {
        image: "slide-03-themes.jpg"
        label: "YOUR STYLE"
        heading: "Light or dark, your colours"
        text: "Pick light or dark and any accent colour you like. The panel, the folders, the login screen, and the Choutes Project apps all follow along."
    }
    ChoutesSlide {
        image: "slide-04-browser.jpg"
        label: "BROWSER"
        heading: "A fresh start on every tab"
        text: "Helium opens on a calm new tab with the time, a search box for the engine you choose, and shortcuts to your favourite sites."
    }
    ChoutesSlide {
        image: "slide-05-files.jpg"
        label: "FILES"
        heading: "Your files, neatly in place"
        text: "Dolphin keeps your documents, pictures, music, and drives in one tidy window, with folders that take on your accent colour."
    }
    ChoutesSlide {
        image: "slide-06-office.jpg"
        label: "WORK"
        heading: "Ready for real work"
        text: "ONLYOFFICE opens Word, Excel, and PowerPoint files as they are, so school and office documents look the way they should."
    }
    ChoutesSlide {
        image: "slide-07-store.jpg"
        label: "SOFTWARE"
        heading: "Apps and games in one place"
        text: "Software brings thousands of apps and games from Flathub and the AUR. See the download size first, install with one click, and get updates when they are ready."
    }
    ChoutesSlide {
        image: "slide-08-gaming.jpg"
        label: "GAMING"
        heading: "Ready for game night"
        text: "Steam, Proton, GameMode, MangoHud, and Gamescope are set up for you. Choose Gaming, Everyday, or Automatic, and gaming mode switches on by itself when a game starts."
    }
    ChoutesSlide {
        image: "slide-09-windows-games.jpg"
        label: "WINDOWS APPS"
        heading: "Windows programs, with a double-click"
        text: "Windows App Support opens .exe and .msi files like Windows does. Games run with Proton through Faugus Launcher for the best performance."
    }
    ChoutesSlide {
        image: "slide-10-games.jpg"
        label: "EVERY GAME"
        heading: "Roblox, Minecraft, and more"
        text: "Sober for Roblox, Prism Launcher for Minecraft, and ProtonPlus for the latest Proton versions are already waiting in your menu."
    }
    ChoutesSlide {
        image: "slide-11-performance.jpg"
        label: "PERFORMANCE"
        heading: "Fast where it counts"
        text: "The XanMod kernel, compressed memory, and tuned system settings keep your desktop smooth and your games quick, even on modest hardware."
    }
    ChoutesSlide {
        image: "slide-12-system.jpg"
        label: "UNDER THE HOOD"
        heading: "Built on solid ground"
        text: "Wayland, Btrfs, and an Arch Linux base that rolls forward with the newest drivers and features, checked by Choutes Project before they reach you."
    }
    ChoutesSlide {
        image: "slide-13-memory.jpg"
        label: "LIGHTWEIGHT"
        heading: "Leaves room for you"
        text: "About 1 GB of memory after login means 4 GB is enough to work and play, and the rest of your memory goes to the things you run."
    }
    ChoutesSlide {
        image: "slide-14-drivers.jpg"
        label: "DRIVERS"
        heading: "The right drivers, found for you"
        text: "Drivers looks at your hardware, shows what is missing or out of date, and lets you search for any driver you want, such as printers or controllers."
    }
    ChoutesSlide {
        image: "slide-15-settings.jpg"
        label: "SETTINGS"
        heading: "Everything within reach"
        text: "System Settings gathers your theme, display, sound, network, and devices in one place, starting with the choices people change most."
    }
    ChoutesSlide {
        image: "slide-16-login.jpg"
        label: "LOGIN SCREEN"
        heading: "A warm welcome every time"
        text: "Your account picture, a clock in your format, and your colours greet you on the login and lock screens, on any display."
    }
    ChoutesSlide {
        image: "slide-17-security.jpg"
        label: "PRIVACY"
        heading: "Your data stays yours"
        text: "Choutes Project collects nothing about you: no tracking and no telemetry. A firewall, signed updates, and sandboxed apps keep your computer safe."
    }
    ChoutesSlide {
        image: "slide-18-community.jpg"
        label: "COMMUNITY"
        heading: "You are not alone"
        text: "Questions, ideas, or a setup to show off? Guides live on help.choutes.com, and the Choutes Project community is happy to help."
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
