/*
    ChoutesOS Setup, Account (module usersq). Who uses this computer: the name, the user name (made from the
    name until it is typed), the name of the computer, the password twice, and whether ChoutesOS signs in by
    itself. Uses the Config object of the Calamares users module (fullName, loginName, hostname, passwords).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import io.calamares.core 1.0
import io.calamares.ui 1.0

import QtQuick

SetupPage {
    id: page
    picture: "user"
    title: qsTr("Create your account")
    subtitle: qsTr("This is the account you sign in with. It can install apps and change settings.")

    readonly property string initials: {
        var parts = String(config.fullName).trim().split(/\s+/).filter(function (p) { return p.length > 0; });
        if (parts.length === 0)
            return "";
        return (parts[0][0] + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase();
    }
    readonly property bool passwordsTyped: password.text.length > 0 && confirm.text.length > 0
    readonly property bool passwordsSame: password.text === confirm.text
    readonly property int strength: {
        var p = password.text;
        if (p.length === 0)
            return 0;
        var score = 0;
        if (p.length >= 8) score++;
        if (p.length >= 12) score++;
        if (/[a-z]/.test(p) && /[A-Z]/.test(p)) score++;
        if (/[0-9]/.test(p)) score++;
        if (/[^A-Za-z0-9]/.test(p)) score++;
        return Math.max(1, Math.min(4, score));
    }

    component FieldLabel: Text {
        color: "#C9C9D6"
        font.family: "Inter"
        font.pixelSize: 13
        font.weight: Font.Medium
    }
    component Hint: Text {
        property bool bad: false
        width: parent ? parent.width : 100
        color: bad ? "#F87171" : "#8A8AA0"
        font.family: "Inter"
        font.pixelSize: 12
        wrapMode: Text.WordWrap
    }
    component Field: Rectangle {
        id: field
        property alias text: input.text
        property alias editor: input
        property string placeholder
        property bool bad: false
        property bool good: false
        property bool secret: false
        property bool shown: false
        property string glyph: ""
        property var validator: null
        signal edited(string value)
        width: parent ? parent.width : 100
        height: 46
        radius: 12
        color: "#17171F"
        border.width: input.activeFocus || bad ? 2 : 1
        border.color: bad ? "#F87171" : (input.activeFocus ? "#8B5CF6" : "#2A2A36")
        opacity: enabled ? 1 : 0.55
        Glyph {
            id: lead
            visible: field.glyph !== ""
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18
            kind: field.glyph
            tint: input.activeFocus ? "#B79CFF" : "#8A8AA0"
        }
        Text {
            anchors.left: input.left
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === "" && !input.activeFocus
            text: field.placeholder
            color: "#6E6E84"
            font.family: "Inter"
            font.pixelSize: 14
        }
        TextInput {
            id: input
            anchors.left: parent.left
            anchors.leftMargin: field.glyph !== "" ? 44 : 14
            anchors.right: tail.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 14
            selectByMouse: true
            clip: true
            echoMode: field.secret && !field.shown ? TextInput.Password : TextInput.Normal
            passwordMaskDelay: 300
            validator: field.validator
            onTextEdited: field.edited(text)
            inputMethodHints: field.secret ? (Qt.ImhNoAutoUppercase | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText) : Qt.ImhNone
        }
        Item {
            id: tail
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            width: field.secret ? 54 : (field.good ? 22 : 0)
            height: 30
            Glyph {
                anchors.centerIn: parent
                visible: field.good && !field.secret
                width: 16
                height: 16
                kind: "check"
                stroke: 2.4
                tint: "#34D399"
            }
            Rectangle {
                anchors.fill: parent
                visible: field.secret
                radius: 8
                color: eyeArea.containsMouse ? "#24242F" : "transparent"
                // Pack 336: a ChoutesOS text switch (Show / Hide) instead of an eye picture.
                Text {
                    anchors.centerIn: parent
                    text: field.shown ? qsTr("Hide") : qsTr("Show")
                    color: eyeArea.containsMouse ? "#FFFFFF" : "#B79CFF"
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    id: eyeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: field.shown = !field.shown
                }
            }
        }
    }
    component Toggle: Rectangle {
        id: toggle
        property bool checked: false
        signal toggled(bool value)
        width: 44
        height: 24
        radius: 12
        color: checked ? "#8B5CF6" : "#2A2A36"
        Behavior on color { ColorAnimation { duration: 120 } }
        Rectangle {
            width: 18
            height: 18
            radius: 9
            y: 3
            x: toggle.checked ? toggle.width - width - 3 : 3
            color: "#FFFFFF"
            Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: toggle.toggled(!toggle.checked)
        }
    }

    Row {
        id: cards
        anchors.fill: parent
        spacing: 20
        readonly property real cardHeight: Math.min(height, Math.max(left.implicitHeight, right.implicitHeight) + 48)

        // Who you are.
        Rectangle {
            width: (cards.width - cards.spacing) / 2
            height: cards.cardHeight
            radius: 16
            color: "#121219"
            border.width: 1
            border.color: "#1F1F2A"
            Column {
                id: left
                x: 24
                y: 24
                width: parent.width - 48
                spacing: 8

                Row {
                    spacing: 16
                    Rectangle {
                        width: 56
                        height: 56
                        radius: 28
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#9D74F8" }
                            GradientStop { position: 1.0; color: "#3B4CE6" }
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: page.initials !== ""
                            text: page.initials
                            color: "#FFFFFF"
                            font.family: "Poppins"
                            font.pixelSize: 20
                            font.weight: Font.DemiBold
                        }
                        Glyph { anchors.centerIn: parent; visible: page.initials === ""; width: 26; height: 26; kind: "user"; tint: "#FFFFFF" }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            text: config.fullName !== "" ? config.fullName : qsTr("Your account")
                            color: "#F3F3F7"
                            font.family: "Poppins"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: config.loginName !== "" ? qsTr("Administrator · %1").arg(config.loginName) : qsTr("Administrator")
                            color: "#8A8AA0"
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                    }
                }
                Item { width: 1; height: 10 }

                FieldLabel { text: qsTr("Your name") }
                Field {
                    id: fullName
                    glyph: "user"
                    placeholder: qsTr("For example: Alex Tan")
                    enabled: config.isEditable("fullName")
                    good: text.trim().length > 0
                    Component.onCompleted: { text = config.fullName; editor.forceActiveFocus(); }
                    onEdited: function (value) { config.setFullName(value); }
                }
                Item { width: 1; height: 6 }

                FieldLabel { text: qsTr("User name") }
                Field {
                    id: loginName
                    glyph: "lock"
                    placeholder: qsTr("Made from your name")
                    enabled: config.isEditable("loginName")
                    bad: text !== "" && config.loginNameStatus !== ""
                    good: text !== "" && config.loginNameStatus === ""
                    text: config.loginName
                    validator: RegularExpressionValidator { regularExpression: /[a-z_][a-z0-9_-]*/ }
                    onEdited: function (value) { config.setLoginName(value); }
                }
                Hint {
                    bad: loginName.bad
                    text: loginName.bad ? config.loginNameStatus : qsTr("Small letters, numbers, - and _ only.")
                }
                Item { width: 1; height: 6 }

                FieldLabel { text: qsTr("Computer name") }
                Field {
                    id: hostName
                    glyph: "desktop"
                    placeholder: qsTr("For example: alex-pc")
                    bad: text !== "" && config.hostnameStatus !== ""
                    good: text !== "" && config.hostnameStatus === ""
                    text: config.hostname
                    validator: RegularExpressionValidator { regularExpression: /[a-zA-Z0-9][-a-zA-Z0-9_]*/ }
                    onEdited: function (value) { config.setHostName(value); }
                }
                Hint {
                    bad: hostName.bad
                    text: hostName.bad ? config.hostnameStatus : qsTr("Other computers on your network see this name.")
                }
            }
        }

        // Keep it safe.
        Rectangle {
            width: (cards.width - cards.spacing) / 2
            height: cards.cardHeight
            radius: 16
            color: "#121219"
            border.width: 1
            border.color: "#1F1F2A"
            Column {
                id: right
                x: 24
                y: 24
                width: parent.width - 48
                spacing: 8

                Row {
                    spacing: 12
                    Rectangle {
                        width: 40
                        height: 40
                        radius: 12
                        color: "#241A40"
                        Glyph { anchors.centerIn: parent; width: 20; height: 20; kind: "shield"; tint: "#B79CFF" }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text { text: qsTr("Password"); color: "#F3F3F7"; font.family: "Poppins"; font.pixelSize: 17; font.weight: Font.DemiBold }
                        Text { text: qsTr("Asked when you sign in and when something needs permission."); color: "#8A8AA0"; font.family: "Inter"; font.pixelSize: 12 }
                    }
                }
                Item { width: 1; height: 10 }

                FieldLabel { text: qsTr("Password") }
                Field {
                    id: password
                    glyph: "lock"
                    secret: true
                    placeholder: qsTr("Choose a password")
                    Component.onCompleted: text = config.userPassword
                    onEdited: function (value) { config.setUserPassword(value); }
                }
                Row {
                    width: parent.width
                    spacing: 6
                    visible: password.text.length > 0
                    Repeater {
                        model: 4
                        Rectangle {
                            width: (parent.width - 18 - strengthText.width - 12) / 4
                            height: 4
                            radius: 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: index < page.strength
                                   ? (page.strength <= 1 ? "#F87171" : page.strength === 2 ? "#FBBF24" : page.strength === 3 ? "#A78BFA" : "#34D399")
                                   : "#24242F"
                        }
                    }
                    Item { width: 6; height: 1 }
                    Text {
                        id: strengthText
                        text: [qsTr("Weak"), qsTr("Weak"), qsTr("Fair"), qsTr("Good"), qsTr("Strong")][page.strength]
                        color: "#A2A2B3"
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                }
                Item { width: 1; height: 6 }

                FieldLabel { text: qsTr("Type it again") }
                Field {
                    id: confirm
                    glyph: "lock"
                    secret: true
                    placeholder: qsTr("The same password")
                    bad: confirm.text.length > 0 && !page.passwordsSame
                    Component.onCompleted: text = config.userPasswordSecondary
                    onEdited: function (value) { config.setUserPasswordSecondary(value); }
                }
                Hint {
                    bad: confirm.bad || (page.passwordsTyped && page.passwordsSame && config.userPasswordValidity === 2)
                    visible: text !== ""
                    text: confirm.bad ? qsTr("The two passwords are not the same.")
                          : (page.passwordsTyped && config.userPasswordValidity !== 0 ? config.userPasswordMessage
                          : (page.passwordsTyped ? qsTr("The passwords match.") : ""))
                    color: bad ? "#F87171" : (page.passwordsTyped && page.passwordsSame && config.userPasswordValidity === 0 ? "#34D399" : "#FBBF24")
                }
                Item { width: 1; height: 14 }

                Rectangle {
                    width: parent.width
                    height: 64
                    radius: 12
                    color: "#17171F"
                    border.width: 1
                    border.color: "#24242F"
                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.right: autoLogin.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text { text: qsTr("Sign in automatically"); color: "#F3F3F7"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.Medium }
                        Text {
                            width: parent.width
                            text: qsTr("ChoutesOS opens without asking for the password.")
                            color: "#8A8AA0"
                            font.family: "Inter"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    Toggle {
                        id: autoLogin
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        checked: config.doAutoLogin
                        onToggled: function (value) { config.setAutoLogin(value); }
                    }
                }
            }
        }
    }
}
