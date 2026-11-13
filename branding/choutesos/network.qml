/*
    Choutes Project installer page: install offline, or connect to the internet first.

    Connecting to the internet is strongly recommended: the newest fixes are installed with the
    system. Installing offline stays possible after a warning (offline, the versions of the
    installation medium are installed, with problems that may already be fixed online). The Wi-Fi list uses the Plasma network management QML module; the password is
    passed to NetworkManager directly, so no secret agent is needed.

    Wi-Fi: the networks around the computer with their signal and security; a password field
    with Show and Hide; a clear message when the password is wrong (the wrong password is not
    kept, so the next try asks for it again); Forget for saved networks; Disconnect for the
    connected one.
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
    property string mode: "online"
    // The warning before an offline installation.
    property bool askOffline: false
    readonly property bool online: networkStatus.connectivity == 4   // NetworkManager: full connectivity

    // The Wi-Fi network being joined, and the network whose last try failed (with the reason).
    property string joiningSsid: ""
    property string failedSsid: ""
    property string failedText: ""
    // The network whose password field is open.
    property string openSsid: ""

    function joinFailed(ssid, text) {
        page.joiningSsid = "";
        page.failedSsid = ssid;
        page.failedText = text;
        page.openSsid = ssid;
    }

    // With "Connect to the internet" chosen, the navigation bar keeps Next disabled until
    // the computer is online. The bar runs in another QML engine and reads this file.
    Settings {
        id: shared
        location: "file:///run/choutesos-installer.conf"
    }
    function publish() {
        shared.setValue("networkPending", page.mode === "online" && !page.online)
        shared.setValue("mode", page.mode)      // read by online-update.sh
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

    // A try that never ends (the network is out of reach): stop waiting after 40 seconds.
    Timer {
        id: joinTimeout
        interval: 40000
        running: page.joiningSsid !== ""
        onTriggered: page.joinFailed(page.joiningSsid,
            qsTr("The network did not answer. Move closer to the router, or check the password and try again."))
    }

    // Small line icons in the Choutes Project purple, drawn as vectors.
    component LineIcon: Canvas {
        id: lineIcon
        property string kind
        property color tint: "#CDB8FF"
        width: 24
        height: 24
        onKindChanged: requestPaint()
        onTintChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            c.scale(lineIcon.width / 24, lineIcon.height / 24);
            c.strokeStyle = lineIcon.tint;
            c.fillStyle = lineIcon.tint;
            c.lineWidth = 2;
            c.lineCap = "round";
            c.lineJoin = "round";
            if (kind === "medium") {
                // USB drive: body and connector.
                c.beginPath(); c.roundedRect(6, 9, 12, 13, 2, 2); c.stroke();
                c.beginPath(); c.rect(8.5, 3, 7, 6); c.stroke();
                c.beginPath();
                c.moveTo(10.5, 5.5); c.lineTo(10.5, 6.5);
                c.moveTo(13.5, 5.5); c.lineTo(13.5, 6.5);
                c.stroke();
            } else if (kind === "lock") {
                c.lineWidth = 1.6;
                c.beginPath(); c.roundedRect(6, 11, 12, 9, 2, 2); c.stroke();
                c.beginPath(); c.arc(12, 11, 3.6, Math.PI, 0); c.stroke();
            } else if (kind === "eye" || kind === "eye-off") {
                c.lineWidth = 1.8;
                c.beginPath();
                c.moveTo(3, 12);
                c.quadraticCurveTo(12, 3, 21, 12);
                c.quadraticCurveTo(12, 21, 3, 12);
                c.stroke();
                c.beginPath(); c.arc(12, 12, 3, 0, Math.PI * 2); c.stroke();
                if (kind === "eye-off") {
                    c.beginPath(); c.moveTo(5, 19); c.lineTo(19, 5); c.stroke();
                }
            } else if (kind === "warning") {
                c.lineWidth = 1.8;
                c.beginPath(); c.moveTo(12, 3.5); c.lineTo(21, 19.5); c.lineTo(3, 19.5); c.closePath(); c.stroke();
                c.beginPath(); c.moveTo(12, 9.5); c.lineTo(12, 13.5); c.stroke();
                c.beginPath(); c.arc(12, 16.6, 1.1, 0, Math.PI * 2); c.fill();
            } else {
                // Wi-Fi: three arcs and a dot.
                for (var i = 0; i < 3; i++) {
                    c.beginPath();
                    c.arc(12, 19, 5 + i * 5, Math.PI * 1.25, Math.PI * 1.75);
                    c.stroke();
                }
                c.beginPath(); c.arc(12, 19, 1.6, 0, Math.PI * 2); c.fill();
            }
        }
    }

    // Signal strength as four bars; the bars that are lit follow the signal.
    component SignalBars: Item {
        id: bars
        property int strength: 0
        property bool active: false
        width: 22
        height: 18
        Repeater {
            model: 4
            Rectangle {
                required property int index
                x: index * 6
                width: 4
                height: 5 + index * 4
                y: bars.height - height
                radius: 1.5
                color: bars.strength > index * 25 ? (bars.active ? "#43C57A" : "#CDB8FF") : "#3A3450"
            }
        }
    }

    // A text button: purple when it is the main action, otherwise outlined.
    component PageButton: Rectangle {
        id: button
        property string label
        property bool primary: false
        property bool danger: false
        property bool enabledState: true
        signal activated()
        width: Math.max(96, buttonText.implicitWidth + 32)
        height: 36
        radius: 10
        opacity: enabledState ? 1 : 0.45
        color: primary ? (buttonArea.containsMouse && enabledState ? "#6A2AF0" : "#5B18E5")
                       : (buttonArea.containsMouse && enabledState ? "#2A2440" : "transparent")
        border.width: primary ? 0 : 1
        border.color: danger ? "#6B3340" : "#3A3450"
        Behavior on color { ColorAnimation { duration: 120 } }
        Text {
            id: buttonText
            anchors.centerIn: parent
            text: button.label
            color: button.danger ? "#FF9AA8" : "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: buttonArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: button.enabledState ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (button.enabledState) button.activated()
        }
    }

    // One of the two choices of the page.
    component Choice: Rectangle {
        id: choice
        property string key
        property string current
        property string title
        property string text
        property string icon
        signal picked(string key)
        readonly property bool chosen: current === key

        height: 132
        radius: 16
        color: chosen ? "#221839" : (choiceArea.containsMouse ? "#1E1A2C" : "#1A1726")
        border.width: chosen ? 2 : 1
        border.color: chosen ? "#7C46F3" : "#2E2843"
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        Rectangle {
            id: choiceIcon
            x: 18
            y: 18
            width: 42
            height: 42
            radius: 12
            color: choice.chosen ? "#3A2A66" : "#262236"
            LineIcon {
                anchors.centerIn: parent
                kind: choice.icon
            }
        }
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 29
            width: 20
            height: 20
            radius: 10
            color: "transparent"
            border.width: 2
            border.color: choice.chosen ? "#9660F8" : "#4A4361"
            Rectangle {
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                color: "#9660F8"
                visible: choice.chosen
            }
        }
        Column {
            x: 18
            y: 72
            width: parent.width - 36
            spacing: 4
            Text {
                width: parent.width
                text: choice.title
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: choice.text
                color: "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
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
        anchors.topMargin: 32
        width: Math.min(parent.width - 64, 680)
        spacing: 16

        // Title and the state of the network.
        Item {
            width: parent.width
            height: Math.max(titleColumn.height, statusPill.height)
            Column {
                id: titleColumn
                anchors.left: parent.left
                anchors.right: statusPill.left
                anchors.rightMargin: 16
                spacing: 6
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
                    text: qsTr("We strongly recommend going online first: the newest fixes and improvements are then installed together with Choutes Project.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }
            Rectangle {
                id: statusPill
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 2
                width: statusText.implicitWidth + 44
                height: 32
                radius: 16
                color: page.online ? "#14301F" : "#231F33"
                border.width: 1
                border.color: page.online ? "#2F6B45" : "#3A3450"
                Rectangle {
                    id: statusDot
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: page.online ? "#43C57A" : "#8E88A6"
                }
                Text {
                    id: statusText
                    anchors.left: statusDot.right
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: page.online ? qsTr("Online")
                        : (networkStatus.activeConnections !== "" && networkStatus.activeConnections.indexOf(":") > 0
                           ? qsTr("No internet access") : qsTr("Offline"))
                    color: "#EEECF6"
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }

        Row {
            width: parent.width
            spacing: 12
            Choice {
                width: (parent.width - parent.spacing) / 2
                key: "online"
                current: page.mode
                onPicked: (key) => page.mode = key
                icon: "wifi"
                title: qsTr("Go online (recommended)")
                text: page.online ? qsTr("You are online. The latest fixes come along with the installation.")
                                  : qsTr("Pick a Wi-Fi network below, or plug in a network cable.")
            }
            Choice {
                width: (parent.width - parent.spacing) / 2
                key: "offline"
                current: page.mode
                onPicked: (key) => { if (page.mode !== "offline") page.askOffline = true; }
                icon: "medium"
                title: qsTr("Stay offline")
                text: qsTr("Not recommended. Only the versions on this installation medium are used.")
            }
        }
    }

    // Wi-Fi networks, shown when "Connect to the internet" is chosen.
    Rectangle {
        id: wifiPanel
        anchors.top: content.bottom
        anchors.topMargin: 16
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: content.width
        radius: 16
        color: "#1A1726"
        border.width: 1
        border.color: "#2E2843"
        visible: page.mode === "online"
        opacity: visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        clip: true

        readonly property bool hasAdapter: devices.wirelessDeviceAvailable
        readonly property bool wifiOn: enabledConnections.wirelessEnabled

        // Header: title, the number of networks, and Wi-Fi on or off.
        Item {
            id: wifiHeader
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 52
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Wi-Fi")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Text {
                anchors.right: wifiSwitch.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                visible: wifiPanel.hasAdapter && wifiPanel.wifiOn
                text: wifiList.count > 0 ? qsTr("%n network(s)", "", wifiList.count) : qsTr("Searching…")
                color: "#8E88A6"
                font.family: "Inter"
                font.pixelSize: 12
            }
            // Wi-Fi on and off.
            Rectangle {
                id: wifiSwitch
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                visible: wifiPanel.hasAdapter
                width: 40
                height: 22
                radius: 11
                color: wifiPanel.wifiOn ? "#7C46F3" : "#3A3450"
                Behavior on color { ColorAnimation { duration: 150 } }
                Rectangle {
                    width: 16
                    height: 16
                    radius: 8
                    y: 3
                    x: wifiPanel.wifiOn ? parent.width - width - 3 : 3
                    color: "#FFFFFF"
                    Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: handler.enableWireless(!wifiPanel.wifiOn)
                }
            }
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: "#2E2843"
            }
        }

        // No Wi-Fi adapter, or Wi-Fi turned off.
        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 24
            width: parent.width - 80
            spacing: 10
            visible: !wifiPanel.hasAdapter || !wifiPanel.wifiOn

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 48
                height: 48
                radius: 14
                color: "#262236"
                LineIcon {
                    anchors.centerIn: parent
                    kind: "wifi"
                    tint: "#8E88A6"
                }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: wifiPanel.hasAdapter ? qsTr("Wi-Fi is turned off") : qsTr("No Wi-Fi adapter on this computer")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: wifiPanel.hasAdapter
                      ? qsTr("Turn on Wi-Fi to see the networks around you.")
                      : qsTr("Plug in a network cable to go online. Staying offline is possible, but not recommended.")
                color: "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 13
                lineHeight: 1.2
            }
            PageButton {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: wifiPanel.hasAdapter
                primary: true
                label: qsTr("Turn On Wi-Fi")
                onActivated: handler.enableWireless(true)
            }
        }

        ListView {
            id: wifiList
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: wifiHeader.bottom
            anchors.bottom: parent.bottom
            anchors.margins: 8
            visible: wifiPanel.hasAdapter && wifiPanel.wifiOn
            model: wifiModel
            clip: true
            spacing: 4
            Controls.ScrollBar.vertical: Controls.ScrollBar { }

            delegate: Rectangle {
                id: row
                width: ListView.view.width
                readonly property bool open: page.openSsid !== "" && page.openSsid === Ssid
                readonly property bool connected: ConnectionState == PlasmaNM.Enums.Activated
                readonly property bool connecting: ConnectionState == PlasmaNM.Enums.Activating
                readonly property bool saved: Uuid !== ""
                readonly property bool secured: SecurityType > PlasmaNM.Enums.NoneSecurity
                // Networks that only need a password; others (enterprise) are handled by NetworkManager.
                readonly property bool passwordType: SecurityType == PlasmaNM.Enums.StaticWep
                    || SecurityType == PlasmaNM.Enums.WpaPsk || SecurityType == PlasmaNM.Enums.Wpa2Psk
                    || SecurityType == PlasmaNM.Enums.SAE
                readonly property int minimum: SecurityType == PlasmaNM.Enums.StaticWep ? 5 : 8
                readonly property bool failed: page.failedSsid !== "" && page.failedSsid === Ssid
                property bool wasConnecting: false

                height: open && !connected ? (failed ? 156 : 124) : 58
                Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                radius: 12
                clip: true
                color: open ? "#211C33" : (rowArea.containsMouse ? "#1F1B2E" : "transparent")
                border.width: open ? 1 : 0
                border.color: failed ? "#6B3340" : "#3A3450"

                // A try of this network that ended without a connection: the password was wrong
                // (or the network did not accept the computer). The wrong password is not kept.
                onConnectingChanged: {
                    if (row.connecting) {
                        row.wasConnecting = true;
                        return;
                    }
                    if (row.wasConnecting && !row.connected && page.joiningSsid === Ssid) {
                        if (row.saved && row.passwordType) {
                            handler.removeConnection(ConnectionPath);
                        }
                        page.joinFailed(Ssid, row.passwordType
                            ? qsTr("Wrong password, or the network did not accept this computer. Check the password and try again.")
                            : qsTr("This network could not be joined. Try again, or choose another network."));
                    }
                    row.wasConnecting = false;
                }
                onConnectedChanged: {
                    if (row.connected && page.joiningSsid === Ssid) {
                        page.joiningSsid = "";
                        page.failedSsid = "";
                        page.openSsid = "";
                    }
                }

                function choose() {
                    if (row.connected || row.connecting) {
                        page.openSsid = row.open ? "" : Ssid;
                        return;
                    }
                    if (row.saved && !row.failed) {
                        page.failedSsid = "";
                        page.joiningSsid = Ssid;
                        handler.activateConnection(ConnectionPath, DevicePath, SpecificPath);
                    } else if (row.passwordType) {
                        page.openSsid = row.open ? "" : Ssid;
                        if (page.openSsid !== "") {
                            password.text = "";
                            password.forceActiveFocus();
                        }
                    } else {
                        page.failedSsid = "";
                        page.joiningSsid = Ssid;
                        handler.addAndActivateConnection(DevicePath, SpecificPath);
                    }
                }
                function join() {
                    if (password.text.length < row.minimum) {
                        return;
                    }
                    if (row.saved) {
                        // A saved profile with a password that did not work: replaced by the new one.
                        handler.removeConnection(ConnectionPath);
                    }
                    page.failedSsid = "";
                    page.joiningSsid = Ssid;
                    page.openSsid = "";
                    handler.addAndActivateConnection(DevicePath, SpecificPath, password.text);
                    password.text = "";
                }

                MouseArea {
                    id: rowArea
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 58
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: row.choose()
                }

                SignalBars {
                    id: bars
                    x: 16
                    y: 20
                    strength: Signal
                    active: row.connected
                }
                Column {
                    anchors.left: bars.right
                    anchors.leftMargin: 14
                    anchors.right: actions.left
                    anchors.rightMargin: 12
                    y: 11
                    spacing: 2
                    Row {
                        width: parent.width
                        spacing: 6
                        Text {
                            text: ItemUniqueName
                            width: Math.min(implicitWidth, parent.width - 22)
                            color: "#EEECF6"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: row.connected ? Font.DemiBold : Font.Medium
                            elide: Text.ElideRight
                        }
                        LineIcon {
                            visible: row.secured
                            kind: "lock"
                            tint: "#8E88A6"
                            width: 16
                            height: 16
                        }
                    }
                    Text {
                        width: parent.width
                        text: row.connected ? qsTr("Connected")
                            : row.connecting ? qsTr("Connecting…")
                            : row.failed ? qsTr("Not connected")
                            : row.saved ? qsTr("Saved")
                            : row.secured ? qsTr("Secured") : qsTr("Open network")
                        color: row.connected ? "#43C57A" : (row.failed ? "#FF9AA8" : "#8E88A6")
                        font.family: "Inter"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }

                // Disconnect and Forget, for the connected network and for saved networks.
                Row {
                    id: actions
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    y: 11
                    spacing: 8
                    Controls.BusyIndicator {
                        visible: row.connecting
                        running: visible
                        width: 28
                        height: 28
                        y: 4
                    }
                    PageButton {
                        visible: row.connected && (rowArea.containsMouse || row.open)
                        label: qsTr("Disconnect")
                        onActivated: handler.deactivateConnection(ConnectionPath, DevicePath)
                    }
                    PageButton {
                        visible: row.saved && !row.connecting && (rowArea.containsMouse || row.open || row.connected)
                        danger: true
                        label: qsTr("Forget")
                        onActivated: {
                            if (page.joiningSsid === Ssid) {
                                page.joiningSsid = "";
                            }
                            page.failedSsid = "";
                            page.openSsid = "";
                            handler.removeConnection(ConnectionPath);
                        }
                    }
                }

                // Password of the chosen network, with Show and Hide, and what went wrong.
                Column {
                    visible: row.open && !row.connected
                    x: 52
                    y: 62
                    width: row.width - 52 - 14
                    spacing: 8

                    Row {
                        width: parent.width
                        spacing: 8
                        Controls.TextField {
                            id: password
                            width: parent.width - connectButton.width - 8
                            height: 38
                            echoMode: reveal.shown ? TextInput.Normal : TextInput.Password
                            placeholderText: qsTr("Password of %1").arg(ItemUniqueName)
                            rightPadding: 40
                            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
                            onAccepted: row.join()
                            Item {
                                id: reveal
                                property bool shown: false
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                width: 38
                                height: 38
                                LineIcon {
                                    anchors.centerIn: parent
                                    kind: reveal.shown ? "eye-off" : "eye"
                                    tint: revealArea.containsMouse ? "#FFFFFF" : "#B4AFC8"
                                    width: 20
                                    height: 20
                                }
                                MouseArea {
                                    id: revealArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: reveal.shown = !reveal.shown
                                }
                                Controls.ToolTip.visible: revealArea.containsMouse
                                Controls.ToolTip.text: reveal.shown ? qsTr("Hide password") : qsTr("Show password")
                            }
                        }
                        PageButton {
                            id: connectButton
                            primary: true
                            label: qsTr("Connect")
                            enabledState: password.text.length >= row.minimum
                            onActivated: row.join()
                        }
                    }
                    Row {
                        width: parent.width
                        spacing: 8
                        visible: row.failed
                        LineIcon {
                            kind: "warning"
                            tint: "#FF9AA8"
                            width: 18
                            height: 18
                        }
                        Text {
                            width: parent.width - 26
                            text: page.failedText
                            color: "#FF9AA8"
                            font.family: "Inter"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                    Text {
                        width: parent.width
                        visible: !row.failed
                        text: password.text.length > 0 && password.text.length < row.minimum
                              ? qsTr("At least %n characters.", "", row.minimum) : ""
                        color: "#8E88A6"
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }

    // Warning before an installation without the internet.
    Rectangle {
        anchors.fill: parent
        visible: page.askOffline
        color: "#B30B0A12"
        z: 100
        MouseArea { anchors.fill: parent }   // the page behind cannot be used

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width - 64, 500)
            height: warnColumn.implicitHeight + 48
            radius: 18
            color: "#1E1A2C"
            border.width: 1
            border.color: "#3A3450"

            Column {
                id: warnColumn
                x: 24
                y: 24
                width: parent.width - 48
                spacing: 12
                Rectangle {
                    width: 44
                    height: 44
                    radius: 12
                    color: "#3A2A1A"
                    LineIcon {
                        anchors.centerIn: parent
                        kind: "warning"
                        tint: "#FFC46B"
                    }
                }
                Text {
                    width: parent.width
                    text: qsTr("Install without the internet?")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
                Text {
                    width: parent.width
                    text: qsTr("Offline, Choutes Project is installed with the versions on this installation medium. Some problems that are already fixed online may still show up until your first update.\n\nYou can continue, but you do so at your own risk.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 13
                    lineHeight: 1.25
                    wrapMode: Text.WordWrap
                }
                Item { width: 1; height: 6 }
                Row {
                    anchors.right: parent.right
                    spacing: 10
                    PageButton {
                        label: qsTr("Stay Offline Anyway")
                        danger: true
                        onActivated: {
                            page.askOffline = false;
                            page.mode = "offline";
                        }
                    }
                    PageButton {
                        label: qsTr("Go Online")
                        primary: true
                        onActivated: page.askOffline = false
                    }
                }
            }
        }
    }
}
