/*
    ChoutesOS installer page: install offline, or connect to the internet first.

    ChoutesOS installs completely from the installation medium, so the internet is
    optional. The Wi-Fi list uses the Plasma network management QML module; the
    password is passed to NetworkManager directly, so no secret agent is needed.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls
import QtCore

import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM

Rectangle {
    id: page
    color: "#15131F"

    // "offline" or "online": what the user chose on this page.
    property string mode: "offline"
    readonly property bool online: networkStatus.connectivity == 4   // NetworkManager: full connectivity

    // With "Connect to the internet" chosen, the navigation bar keeps Next disabled until
    // the computer is online. The bar runs in another QML engine and reads this file.
    Settings {
        id: shared
        location: "file:///run/choutesos-installer.conf"
    }
    function publish() {
        shared.setValue("networkPending", page.mode === "online" && !page.online)
        shared.sync()
    }
    onModeChanged: publish()
    onOnlineChanged: publish()
    Component.onCompleted: publish()

    PlasmaNM.NetworkStatus { id: networkStatus }
    PlasmaNM.AvailableDevices { id: devices }
    PlasmaNM.EnabledConnections { id: enabledConnections }
    PlasmaNM.Handler { id: handler }
    PlasmaNM.NetworkModel { id: connectionModel }
    PlasmaNM.MobileProxyModel {
        id: wifiModel
        sourceModel: connectionModel
        showSavedMode: false
    }

    Timer {
        interval: 10000
        repeat: true
        running: page.visible && page.mode === "online" && devices.wirelessDeviceAvailable
        triggeredOnStart: true
        onTriggered: handler.requestScan()
    }

    // Inline components cannot use the ids of this file: the current choice is passed in
    // and the click is reported back.
    component Choice: Rectangle {
        id: choice
        property string key
        property string current
        property string title
        property string text
        property string icon
        signal picked(string key)
        readonly property bool selected: current === key

        height: 92
        radius: 14
        color: selected ? "#241A3F" : (choiceArea.containsMouse ? "#1E1A2C" : "#1A1726")
        border.width: selected ? 2 : 1
        border.color: selected ? "#7C46F3" : "#2E2843"
        Behavior on color { ColorAnimation { duration: 120 } }

        // Line icon in the ChoutesOS purple: an installation medium or a Wi-Fi signal.
        Rectangle {
            id: choiceIcon
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            width: 44
            height: 44
            radius: 12
            color: choice.selected ? "#3A2A66" : "#262236"
            Canvas {
                anchors.centerIn: parent
                width: 24
                height: 24
                property string kind: choice.icon
                onKindChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    c.strokeStyle = "#CDB8FF";
                    c.fillStyle = "#CDB8FF";
                    c.lineWidth = 2;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    if (kind === "medium") {
                        // USB drive: body and connector.
                        c.beginPath();
                        c.roundedRect(6, 9, 12, 13, 2, 2);
                        c.stroke();
                        c.beginPath();
                        c.rect(8.5, 3, 7, 6);
                        c.stroke();
                        c.beginPath();
                        c.moveTo(10.5, 5.5); c.lineTo(10.5, 6.5);
                        c.moveTo(13.5, 5.5); c.lineTo(13.5, 6.5);
                        c.stroke();
                    } else {
                        // Wi-Fi: three arcs and a dot.
                        for (var i = 0; i < 3; i++) {
                            c.beginPath();
                            c.arc(12, 19, 5 + i * 5, Math.PI * 1.25, Math.PI * 1.75);
                            c.stroke();
                        }
                        c.beginPath();
                        c.arc(12, 19, 1.6, 0, Math.PI * 2);
                        c.fill();
                    }
                }
            }
        }
        Column {
            anchors.left: choiceIcon.right
            anchors.leftMargin: 16
            anchors.right: radio.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                width: parent.width
                text: choice.title
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: choice.text
                color: "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
        Rectangle {
            id: radio
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
            radius: 10
            color: "transparent"
            border.width: 2
            border.color: choice.selected ? "#9660F8" : "#4A4361"
            Rectangle {
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                color: "#9660F8"
                visible: choice.selected
            }
        }
        MouseArea {
            id: choiceArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: choice.picked(choice.key)
        }
    }

    Column {
        id: content
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 36
        width: Math.min(parent.width - 64, 640)
        spacing: 18

        Text {
            width: parent.width
            text: qsTr("Internet connection")
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 24
            font.weight: Font.DemiBold
        }
        Text {
            width: parent.width
            text: qsTr("Everything ChoutesOS needs is on this installation medium, so an internet connection is optional. Updates can be installed after the first start.")
            color: "#B4AFC8"
            font.family: "Inter"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // Current state of the network.
        Rectangle {
            width: parent.width
            height: 44
            radius: 22
            color: page.online ? "#14301F" : "#2A2415"
            border.width: 1
            border.color: page.online ? "#2F6B45" : "#5C4B22"
            Rectangle {
                id: dot
                anchors.left: parent.left
                anchors.leftMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                radius: 5
                color: page.online ? "#43C57A" : "#F2B84B"
            }
            Text {
                anchors.left: dot.right
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                text: page.online
                      ? qsTr("Connected to the internet")
                      : (networkStatus.activeConnections !== "" && networkStatus.activeConnections.indexOf(":") > 0
                         ? qsTr("Connected to a network without internet access")
                         : qsTr("Not connected"))
                color: "#EEECF6"
                font.family: "Inter"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }

        Choice {
            width: parent.width
            key: "offline"
            current: page.mode
            onPicked: (key) => page.mode = key
            icon: "medium"
            title: qsTr("Install offline")
            text: qsTr("Recommended. ChoutesOS installs from this installation medium; no internet is needed.")
        }
        Choice {
            width: parent.width
            key: "online"
            current: page.mode
            onPicked: (key) => page.mode = key
            icon: "wifi"
            title: qsTr("Connect to the internet")
            text: page.online
                  ? qsTr("Connected. You can continue.")
                  : (devices.wirelessDeviceAvailable
                     ? qsTr("Choose a Wi-Fi network below, or connect a network cable. Next is available once you are online.")
                     : qsTr("No Wi-Fi adapter was found. Connect a network cable; Next is available once you are online."))
        }
    }

    // Wi-Fi networks, shown when "Connect to the internet" is chosen.
    Rectangle {
        anchors.top: content.bottom
        anchors.topMargin: 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: content.width
        radius: 14
        color: "#1A1726"
        border.width: 1
        border.color: "#2E2843"
        visible: page.mode === "online" && devices.wirelessDeviceAvailable
        clip: true

        Text {
            anchors.centerIn: parent
            visible: !enabledConnections.wirelessEnabled
            text: qsTr("Wi-Fi is turned off.")
            color: "#B4AFC8"
            font.family: "Inter"
            font.pixelSize: 13
        }

        ListView {
            id: wifiList
            anchors.fill: parent
            anchors.margins: 6
            visible: enabledConnections.wirelessEnabled
            model: wifiModel
            clip: true
            spacing: 2
            property int expanded: -1
            Controls.ScrollBar.vertical: Controls.ScrollBar { }

            delegate: Rectangle {
                id: row
                width: ListView.view.width
                height: index === wifiList.expanded ? 96 : 46
                radius: 10
                color: rowArea.containsMouse || index === wifiList.expanded ? "#241F35" : "transparent"

                readonly property bool connected: ConnectionState == PlasmaNM.Enums.Activated
                readonly property bool connecting: ConnectionState == PlasmaNM.Enums.Activating
                // Networks that only need a password; others (open, enterprise) are handled by NetworkManager.
                readonly property bool needsPassword: !Uuid && (SecurityType == PlasmaNM.Enums.StaticWep
                    || SecurityType == PlasmaNM.Enums.WpaPsk || SecurityType == PlasmaNM.Enums.Wpa2Psk
                    || SecurityType == PlasmaNM.Enums.SAE)

                function connectNetwork() {
                    if (row.connected || row.connecting) {
                        return;
                    }
                    if (Uuid) {
                        handler.activateConnection(ConnectionPath, DevicePath, SpecificPath);
                    } else if (row.needsPassword) {
                        wifiList.expanded = index;
                        password.text = "";
                        password.forceActiveFocus();
                    } else {
                        handler.addAndActivateConnection(DevicePath, SpecificPath);
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 46
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.connectNetwork()
                }
                Kirigami.Icon {
                    id: wifiIcon
                    x: 12
                    y: 11
                    width: 24
                    height: 24
                    source: ConnectionIcon
                }
                Text {
                    anchors.left: wifiIcon.right
                    anchors.leftMargin: 12
                    anchors.right: stateText.left
                    anchors.rightMargin: 12
                    y: 14
                    text: ItemUniqueName
                    color: "#EEECF6"
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: row.connected ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                }
                Text {
                    id: stateText
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    y: 15
                    text: row.connected ? qsTr("Connected") : (row.connecting ? qsTr("Connecting…") : "")
                    color: row.connected ? "#43C57A" : "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 12
                }

                // Password entry for the chosen network.
                Row {
                    visible: index === wifiList.expanded
                    x: 48
                    y: 50
                    spacing: 8
                    Controls.TextField {
                        id: password
                        width: row.width - 48 - 110 - 22
                        height: 36
                        echoMode: TextInput.Password
                        placeholderText: qsTr("Wi-Fi password")
                        onAccepted: joinButton.join()
                    }
                    Rectangle {
                        id: joinButton
                        width: 110
                        height: 36
                        radius: 10
                        color: joinArea.containsMouse ? "#6A2AF0" : "#5B18E5"
                        opacity: password.text.length >= 5 ? 1 : 0.5
                        function join() {
                            if (password.text.length < 5) {
                                return;
                            }
                            handler.addAndActivateConnection(DevicePath, SpecificPath, password.text);
                            wifiList.expanded = -1;
                        }
                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Connect")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: joinArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: joinButton.join()
                        }
                    }
                }
            }
        }
    }
}
