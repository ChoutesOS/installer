/*
    ChoutesOS Setup, Network (notesqml@network). At the top the state of the connection and the choice
    Online / Offline; under it the Wi-Fi networks (Plasma network management QML module; networks are joined by
    choutes-wifi-join, a root service of the installation medium). Online installs the newest updates with
    ChoutesOS; offline installs the versions of the installation medium (the ChoutesOS kernels are on the
    medium too), after a warning.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls
import QtCore

import org.kde.kirigami as Kirigami
import org.kde.plasma.networkmanagement as PlasmaNM

Rectangle {
    id: page
    color: "transparent"

    // "offline" or "online": what the user chose on this page.
    property string mode: "online"
    // The kernel follows the processor (online-update.sh); there is no Kernel page.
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
        location: "file:///run/choutes-installer.conf"
    }
    function publish() {
        shared.setValue("networkPending", page.mode === "online" && !page.online)
        shared.setValue("mode", page.mode)      // read by online-update.sh
        shared.sync()
    }
    onModeChanged: publish()
    onOnlineChanged: publish()
    Component.onCompleted: publish()

    // The processor level, written by choutes-install: x86-64-v3 processors use the modern kernel,
    // which is downloaded during the installation, so they cannot install offline.
    Settings {
        id: cpuInfo
        location: "file:///run/choutes-cpu.conf"
    }
    readonly property bool modernCpu: false     // the kernels of ChoutesOS are on the medium: offline works for every processor

    // Wi-Fi networks are joined by choutes-wifi-join (a root service of the installation medium,
    // with nmcli): the page writes a request, the service answers in result.conf. Texts are sent
    // as hexadecimal UTF-8, so no character of a name or a password can break the file.
    Settings {
        id: wifiRequest
        location: "file:///run/choutes-wifi/request.conf"
    }
    Settings {
        id: wifiResult
        location: "file:///run/choutes-wifi/result.conf"
    }
    property string requestId: ""
    function hex(text) {
        var e = "";
        try { e = encodeURIComponent(String(text)); } catch (error) { e = ""; }
        var out = "";
        for (var i = 0; i < e.length; i++) {
            if (e[i] === "%") {
                out += e.substr(i + 1, 2).toLowerCase();
                i += 2;
            } else {
                var h = e.charCodeAt(i).toString(16);
                out += (h.length < 2 ? "0" : "") + h;
            }
        }
        return out;
    }
    function wifiJoin(action, ssid, password, devicePath) {
        page.failedSsid = "";
        page.joiningSsid = ssid;
        page.openSsid = "";
        page.requestId = String(Date.now());
        wifiRequest.setValue("action", action);
        wifiRequest.setValue("ssid", page.hex(ssid));
        wifiRequest.setValue("password", page.hex(password));
        wifiRequest.setValue("device", page.hex(devicePath));
        wifiRequest.setValue("id", page.requestId);
        wifiRequest.sync();
    }
    Timer {
        interval: 500
        repeat: true
        running: page.joiningSsid !== "" && page.requestId !== ""
        onTriggered: {
            wifiResult.sync();
            if (String(wifiResult.value("id", "")) !== page.requestId)
                return;
            var status = String(wifiResult.value("status", ""));
            var ssid = page.joiningSsid;
            page.requestId = "";
            if (status === "ok") {
                page.joiningSsid = "";
                page.failedSsid = "";
            } else if (status === "wrong") {
                page.joinFailed(ssid, qsTr("Wrong password. Check the password and try again."));
            } else if (status === "notfound") {
                page.joinFailed(ssid, qsTr("This network is out of reach now. Move closer to the router and try again."));
            } else {
                page.joinFailed(ssid, qsTr("This network could not be joined. Try again, or choose another network."));
            }
        }
    }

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

    // A try that never ends (the network is out of reach): stop waiting after 100 seconds (the
    // service tries WPA2 and then WPA3 when a network offers both).
    Timer {
        id: joinTimeout
        interval: 100000
        running: page.joiningSsid !== ""
        onTriggered: page.joinFailed(page.joiningSsid,
            qsTr("The network did not answer. Move closer to the router, or check the password and try again."))
    }

    // Small line icons in the ChoutesOS purple, drawn as vectors.
    component LineIcon: Canvas {
        id: lineIcon
        property string kind
        property color tint: "#B79CFF"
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
            } else if (kind === "reveal" || kind === "conceal") {
                // Pack 338 (B19/B20): the ChoutesOS show/hide sign (the pill of the logo with a dot; stroked through: hide).
                c.lineWidth = 1.8;
                c.beginPath(); c.roundedRect(2.5, 7, 19, 10, 5, 5); c.stroke();
                c.beginPath(); c.arc(12, 12, 2.2, 0, Math.PI * 2); c.fill();
                if (kind === "conceal") {
                    c.beginPath(); c.moveTo(4.5, 19.5); c.lineTo(19.5, 4.5); c.stroke();
                }
            } else if (kind === "cable") {
                // Network cable: plug and cord.
                c.beginPath(); c.roundedRect(7, 3, 10, 9, 2, 2); c.stroke();
                c.beginPath(); c.moveTo(10, 3); c.lineTo(10, 6); c.moveTo(14, 3); c.lineTo(14, 6); c.stroke();
                c.beginPath(); c.moveTo(12, 12); c.lineTo(12, 15); c.quadraticCurveTo(12, 20, 17, 20); c.lineTo(21, 20); c.stroke();
            } else if (kind === "check") {
                c.lineWidth = 2.4;
                c.beginPath(); c.moveTo(6, 12.5); c.lineTo(10, 16.5); c.lineTo(18, 8); c.stroke();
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
                color: bars.strength > index * 25 ? (bars.active ? "#43C57A" : "#B79CFF") : "#33333F"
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
        radius: 6
        opacity: enabledState ? 1 : 0.45
        color: primary ? (buttonArea.containsMouse && enabledState ? "#6A2AF0" : "#7C3AED")
                       : (buttonArea.containsMouse && enabledState ? "#1C1C26" : "transparent")
        border.width: primary ? 0 : 1
        border.color: danger ? "#6B3340" : "#33333F"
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

    // (pack 327: the hero card with the two ways to install is replaced by the status card at the top)
    // The state of the connection, and Online or Offline.
    Rectangle {
        id: statusCard
        x: 0
        y: 0
        width: page.width
        height: 96
        radius: 16
        color: "#121219"
        border.width: 1
        border.color: page.online && page.mode === "online" ? "#1F5A3F" : "#1F1F2A"
        readonly property color tone: page.mode === "offline" ? "#FBBF24" : (page.online ? "#34D399" : "#A78BFA")
        Rectangle {
            id: statusIcon
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            width: 52
            height: 52
            radius: 26
            color: page.mode === "offline" ? "#2A2110" : (page.online ? "#0E2A20" : "#241A40")
            Glyph {
                anchors.centerIn: parent
                width: 26
                height: 26
                kind: page.mode === "offline" ? "medium" : (page.online ? "check" : "wifi")
                tint: statusCard.tone
            }
        }
        Column {
            anchors.left: statusIcon.right
            anchors.leftMargin: 18
            anchors.right: modeSwitch.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                width: parent.width
                text: page.mode === "offline" ? qsTr("Installing offline")
                    : page.online ? qsTr("You're online")
                    : (networkStatus.activeConnections !== "" && networkStatus.activeConnections.indexOf(":") > 0
                       ? qsTr("Connected, but no internet") : qsTr("Let's get you online"))
                color: "#F3F3F7"
                font.family: "Poppins"
                font.pixelSize: 19
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: page.mode === "offline"
                      ? qsTr("Only the versions on this installation medium are installed. Updates come later.")
                      : page.online ? qsTr("The newest fixes and improvements are installed together with ChoutesOS.")
                      : qsTr("Choose a Wi-Fi network below, or plug in a network cable.")
                color: "#A2A2B3"
                font.family: "Inter"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
        Rectangle {
            id: modeSwitch
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            width: 228
            height: 42
            radius: 12
            color: "#17171F"
            border.width: 1
            border.color: "#24242F"
            Row {
                anchors.fill: parent
                anchors.margins: 4
                spacing: 4
                Repeater {
                    model: [{ "key": "online", "label": qsTr("Online") }, { "key": "offline", "label": qsTr("Offline") }]
                    Rectangle {
                        width: (modeSwitch.width - 12) / 2
                        height: 34
                        radius: 9
                        readonly property bool chosen: page.mode === modelData.key
                        color: chosen ? "#8B5CF6" : (optArea.containsMouse ? "#20202B" : "transparent")
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: parent.chosen ? "#FFFFFF" : "#A2A2B3"
                            font.family: "Inter"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: optArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData.key === "offline" && page.mode !== "offline")
                                    page.askOffline = true;
                                else
                                    page.mode = modelData.key;
                            }
                        }
                    }
                }
            }
        }
    }

    // Offline: what that means.
    Rectangle {
        x: 0
        y: statusCard.height + 16
        width: page.width
        height: page.height - y
        radius: 16
        color: "#121219"
        border.width: 1
        border.color: "#1F1F2A"
        visible: page.mode === "offline"
        Column {
            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 460)
            spacing: 12
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 64
                height: 64
                radius: 32
                color: "#2A2110"
                Glyph { anchors.centerIn: parent; width: 30; height: 30; kind: "medium"; tint: "#FBBF24" }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Everything comes from this installation medium")
                color: "#FFFFFF"
                font.family: "Poppins"
                font.pixelSize: 18
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("The ChoutesOS kernel for this processor is installed from the medium too. Connect any time later and Settings > ChoutesOS Update brings everything up to date.")
                color: "#A2A2B3"
                font.family: "Inter"
                font.pixelSize: 13
                lineHeight: 1.3
                wrapMode: Text.WordWrap
            }
            Item { width: 1; height: 4 }
            PageButton {
                anchors.horizontalCenter: parent.horizontalCenter
                primary: true
                label: qsTr("Go online instead")
                onActivated: page.mode = "online"
            }
        }
    }

    // Wi-Fi networks, shown when "Connect to the internet" is chosen.
    Rectangle {
        id: wifiPanel
        x: 0
        y: statusCard.height + 16
        width: page.width
        height: page.height - y
        radius: 16
        color: "#121219"
        border.width: 1
        border.color: "#1F1F2A"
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
            height: 56
            Text {
                anchors.left: parent.left
                anchors.leftMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Wi-Fi")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
            Text {
                anchors.right: wifiSwitch.left
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                visible: wifiPanel.hasAdapter && wifiPanel.wifiOn
                text: wifiList.count > 0 ? qsTr("%n network(s)", "", wifiList.count) : qsTr("Searching…")
                color: "#8A8AA0"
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
                radius: 6
                color: wifiPanel.wifiOn ? "#8B5CF6" : "#33333F"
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
                color: "#2A2A35"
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
                radius: 6
                color: "#22222C"
                LineIcon {
                    anchors.centerIn: parent
                    kind: "wifi"
                    tint: "#8A8AA0"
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
                      : qsTr("Plug in a network cable to go online, or choose Offline above.")
                color: "#A2A2B3"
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
                width: ListView.view.width - 16   // room for the scroll bar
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
                radius: 6
                clip: true
                color: open ? "#211C33" : (rowArea.containsMouse ? "#1F1B2E" : "transparent")
                border.width: open ? 1 : 0
                border.color: failed ? "#6B3340" : "#33333F"

                // A try that ends without a connection is reported by choutes-wifi-join (it also
                // removes the wrong password, so the next try asks for it again).
                onConnectingChanged: row.wasConnecting = row.connecting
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
                        page.wifiJoin("up", Ssid, "", DevicePath);
                    } else if (row.passwordType) {
                        page.openSsid = row.open ? "" : Ssid;
                        if (page.openSsid !== "") {
                            password.text = "";
                            password.forceActiveFocus();
                        }
                    } else if (!row.secured) {
                        page.wifiJoin("join", Ssid, "", DevicePath);
                    } else {
                        // Enterprise networks: the network editor of Plasma asks for the details.
                        page.failedSsid = "";
                        page.joiningSsid = Ssid;
                        handler.addAndActivateConnection(DevicePath, SpecificPath);
                    }
                }
                function join() {
                    if (password.text.length < row.minimum) {
                        return;
                    }
                    // A saved profile of this network is replaced by the service.
                    page.wifiJoin("join", Ssid, password.text, DevicePath);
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
                            color: "#F3F3F7"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: row.connected ? Font.DemiBold : Font.Medium
                            elide: Text.ElideRight
                        }
                        LineIcon {
                            visible: row.secured
                            kind: "lock"
                            tint: "#8A8AA0"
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
                        color: row.connected ? "#43C57A" : (row.failed ? "#FF9AA8" : "#8A8AA0")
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
                                // Pack 338 (B19/B20): the graphical ChoutesOS show/hide sign, not text and not Raye's eye.
                                LineIcon {
                                    anchors.centerIn: parent
                                    kind: reveal.shown ? "conceal" : "reveal"
                                    tint: revealArea.containsMouse ? "#FFFFFF" : "#B79CFF"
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
                        color: "#8A8AA0"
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
            color: "#17171F"
            border.width: 1
            border.color: "#33333F"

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
                    color: "#2A2110"
                    LineIcon {
                        anchors.centerIn: parent
                        kind: "warning"
                        tint: "#FFC46B"
                    }
                }
                Text {
                    width: parent.width
                    text: page.modernCpu ? qsTr("This processor needs the internet") : qsTr("Install without the internet?")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
                Text {
                    width: parent.width
                    text: qsTr("Offline, ChoutesOS is installed with the versions on this installation medium. Some problems that are already fixed online may still show up until your first update.")
                    color: "#A2A2B3"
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
                        label: qsTr("Install offline")
                        danger: true
                        visible: !page.modernCpu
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
