// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "user": the accounts, and the conversation with PAM.
//
// The accounts are a row of plates. The current account is large and has the accent color. With
// more than `shown` accounts, the row shows the first ones, and a button opens the full list
// with a search. The same page has "Other account", which asks for a user name. The form "list"
// shows the accounts as rows, for a side panel.
//
// The field shows the prompt of PAM as its placeholder: a password, a code, or a different
// question. A prompt that the user answered stays above the field as a chip with a check. The
// field shows its state with an icon: Caps Lock, a spinner, a check. A wrong answer makes the
// edge of the field red and moves the field. The spring of that move is the spring of the lock
// screen. With reduced motion the field does not move, and an
// error icon shows in it. The greeter clears the field after each attempt.
//
// A message of PAM shows below the field with its own text. The greeter adds no sentence. An
// account that is locked has no field: a chip with a lock gives the time that stays. After a
// wrong answer, a chip gives the attempts that stay, when PAM tells them.
Item {
    id: root

    property GreeterModel greeter
    property string place: "free"
    // "card", "list" or "plain". "plain" puts each part at the left, for a layout with no surface.
    property string form
    // The number of accounts in the row before the full list.
    property int shown: 5

    readonly property var _users: greeter.users
    readonly property bool _list: form === "list"
    readonly property bool _left: form === "plain" || _list
    readonly property bool _named: greeter.entry === "name"
    readonly property bool _all: greeter.page === "all" && !_named
    readonly property bool _busy: greeter.phase === "checking" || greeter.phase === "open"
    readonly property bool _locked: greeter.phase === "locked"
    readonly property bool _many: _users.length > shown
    readonly property var _row: _many ? _users.slice(0, shown - 1) : _users
    readonly property var _found: {
        const text = search.text.trim().toLowerCase();
        const list = [];
        for (let i = 0; i < _users.length && list.length < 6; ++i) {
            const user = _users[i];
            if (text === "" || user.fullName.toLowerCase().includes(text) || user.name.includes(text))
                list.push({
                    "index": i,
                    "user": user
                });
        }
        return list;
    }
    property real _shake: 0
    property bool _jump: false

    function takeFocus() {
        if (_all)
            search.forceActiveFocus();
        else if (_named && greeter.typedName === "")
            nameField.forceActiveFocus();
        else if (_locked)
            // A locked account has no field. The keys stay on the widget, and Tab goes to the
            // accounts.
            root.forceActiveFocus();
        else
            field.forceActiveFocus();
    }

    // A different account or a different page moves the keys to its field. The field is visible
    // only after the bindings have their new values.
    function _refocus() {
        if (!Session.capture)
            Qt.callLater(takeFocus);
    }

    implicitWidth: 320
    implicitHeight: column.implicitHeight
    Component.onCompleted: field.text = greeter.draft

    Connections {
        target: root.greeter

        function onRefused() {
            if (Motion.reduced || !root.greeter.animated)
                return;
            root._jump = true;
            root._shake = Metrics.space12;
            root._jump = false;
            root._shake = 0;
        }

        function onDraftChanged() {
            if (field.text !== root.greeter.draft)
                field.text = root.greeter.draft;
        }

        function onPageChanged() {
            search.clear();
            root._refocus();
        }

        function onCurrentChanged() {
            root._refocus();
        }

        function onEntryChanged() {
            root._refocus();
        }
    }

    Behavior on _shake {
        enabled: !root._jump

        SpringAnimation {
            spring: Motion.springFor(Motion.snapOmega, 0.25)
            damping: Motion.dampingFor(Motion.snapOmega, 0.25)
            epsilon: 0.05
        }
    }

    // One account in the row. The current account is large, so that shape shows the state.
    component Person: Item {
        id: person

        required property int index
        required property var modelData
        readonly property bool _current: index === root.greeter.current
        readonly property bool _pressable: root._users.length > 1 && !root._busy
        // A key, and not a press, gave the plate the focus. The ring shows only then.
        property bool _keyboard: false
        readonly property bool visualFocus: activeFocus && _keyboard

        onActiveFocusChanged: _keyboard = activeFocus && !tap.pressed
        width: plate.size
        height: 56
        activeFocusOnTab: _pressable
        scale: tap.pressed && _pressable ? Metrics.pressScale : 1

        Accessible.role: Accessible.RadioButton
        Accessible.name: modelData.fullName
        Accessible.checkable: true
        Accessible.checked: _current
        Accessible.onPressAction: root.greeter.pick(index)
        Keys.onReturnPressed: root.greeter.pick(index)
        Keys.onSpacePressed: root.greeter.pick(index)

        Behavior on scale {
            SnapSpring {
                epsilon: 0.002
            }
        }

        Avatar {
            id: plate

            anchors.verticalCenter: parent.verticalCenter
            name: person.modelData.fullName
            size: person._current ? 56 : 36
            width: size
            height: size
            tone: person._current ? Theme.accent : Theme.muted

            Behavior on size {
                enabled: root.greeter.animated

                FlowSpring {}
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.hover
                visible: hover.hovered && person._pressable && !person._current
            }

            FocusRing {
                target: person
                around: plate.radius
            }
        }

        HoverHandler {
            id: hover
        }

        TapHandler {
            id: tap

            enabled: person._pressable
            onTapped: root.greeter.pick(person.index)
        }
    }

    Column {
        id: column

        width: root.width
        spacing: Metrics.gapLoose

        // ── The accounts as a row ───────────────────────────────────────────
        Row {
            anchors.horizontalCenter: root._left ? undefined : parent.horizontalCenter
            visible: !root._list && !root._named && !root._all
            spacing: Metrics.gapLoose

            Repeater {
                model: root._row

                Person {}
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "more"
                text: "All accounts"
                enabled: !root._busy
                onClicked: root.greeter.page = "all"
            }
        }

        Row {
            anchors.horizontalCenter: root._left ? undefined : parent.horizontalCenter
            visible: !root._list && !root._named && !root._all && root.greeter.account !== null
            spacing: Metrics.gap

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.greeter.account ? root.greeter.account.fullName : ""
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            // A session of this account runs. The login goes back to it.
            Chip {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.greeter.account !== null && root.greeter.account.open
                text: "Session open"
            }
        }

        // ── The accounts as rows, for a side panel ──────────────────────────
        Column {
            width: parent.width
            visible: root._list && !root._named && !root._all

            Repeater {
                model: root._row

                ListRow {
                    required property int index
                    required property var modelData

                    width: parent.width
                    icon: "user"
                    text: modelData.fullName
                    value: modelData.open ? "Session open" : ""
                    selected: index === root.greeter.current
                    enabled: !root._busy
                    onClicked: root.greeter.pick(index)
                }
            }

            ListRow {
                width: parent.width
                icon: "more"
                text: "All accounts"
                enabled: !root._busy
                onClicked: root.greeter.page = "all"
            }
        }

        // ── The full list, with a search ────────────────────────────────────
        Column {
            width: parent.width
            visible: root._all
            spacing: Metrics.gap

            Row {
                width: parent.width
                spacing: Metrics.gap

                IconButton {
                    id: allBack

                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "back"
                    text: "Back"
                    onClicked: root.greeter.page = "main"
                }

                SearchField {
                    id: search

                    width: parent.width - allBack.width - parent.spacing
                    placeholderText: "Search " + root._users.length + " accounts"
                }
            }

            Column {
                width: parent.width

                Repeater {
                    model: root._found

                    ListRow {
                        required property var modelData

                        width: parent.width
                        icon: "user"
                        text: modelData.user.fullName
                        value: modelData.user.open ? "Session open" : modelData.user.name
                        selected: modelData.index === root.greeter.current
                        onClicked: root.greeter.pick(modelData.index)
                    }
                }

                EmptyState {
                    width: parent.width
                    visible: root._found.length === 0
                    iconName: "user"
                    text: "No accounts"
                }

                ListRow {
                    width: parent.width
                    icon: "edit"
                    text: "Other account"
                    onClicked: root.greeter.askName()
                }
            }
        }

        // ── The user name, for an account that the list does not show ───────
        Row {
            width: parent.width
            visible: root._named
            spacing: Metrics.gap

            IconButton {
                id: nameBack

                anchors.verticalCenter: parent.verticalCenter
                visible: root._users.length > 0
                iconName: "back"
                text: "Accounts"
                enabled: !root._busy
                onClicked: root.greeter.pick(Math.max(0, root.greeter.current))
            }

            InputField {
                id: nameField

                width: parent.width - (nameBack.visible ? nameBack.width + parent.spacing : 0)
                placeholderText: "User name"
                text: root.greeter.typedName
                enabled: !root._busy
                onTextEdited: root.greeter.typedName = text
                onAccepted: field.forceActiveFocus()
            }
        }

        // ── The prompts that the user answered ──────────────────────────────
        Row {
            anchors.horizontalCenter: root._left ? undefined : parent.horizontalCenter
            visible: root.greeter.done.length > 0 && !root._all
            spacing: Metrics.gap

            Repeater {
                model: root.greeter.done

                Chip {
                    required property string modelData

                    text: modelData
                    iconName: "check"
                    tone: "success"
                }
            }
        }

        // ── The prompt ──────────────────────────────────────────────────────
        Row {
            width: parent.width
            visible: !root._locked && !root._all
            spacing: Metrics.gap

            transform: Translate {
                x: root._shake
            }

            InputField {
                id: field

                width: parent.width - send.width - parent.spacing
                placeholderText: root.greeter.prompt.text
                echoMode: root.greeter.prompt.kind === "secret" ? TextInput.Password : TextInput.Normal
                enabled: !root._busy && !root._locked
                rightPadding: Metrics.space12 + Metrics.iconSize + Metrics.space8
                onTextEdited: root.greeter.draft = text
                onAccepted: root.greeter.submit()

                Rectangle {
                    anchors.fill: parent
                    // The ground of the field has this radius.
                    radius: Metrics.radiusControl + 2
                    color: "transparent"
                    border.width: Metrics.focusWidth
                    border.color: Theme.danger
                    opacity: root.greeter.phase === "error" ? 1 : 0

                    Behavior on opacity {
                        Fade {}
                    }
                }

                // Caps Lock changes what the user types, so the field shows it.
                Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space12
                    anchors.verticalCenter: parent.verticalCenter
                    name: "capsLock"
                    color: Theme.warning
                    visible: root.greeter.capsLock && !root._busy && !wrong.visible
                }
                // With reduced motion the field does not move. This icon shows the wrong answer.
                Icon {
                    id: wrong

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space12
                    anchors.verticalCenter: parent.verticalCenter
                    name: "error"
                    color: Theme.danger
                    visible: root.greeter.phase === "error" && Motion.reduced
                }
                Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space12
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    color: Theme.success
                    visible: root.greeter.phase === "open"
                }
                Spinner {
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space12
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.greeter.phase === "checking"
                }
            }

            // A press does what Return does, for a touch screen and for a switch device.
            IconButton {
                id: send

                anchors.verticalCenter: parent.verticalCenter
                iconName: "arrowRight"
                text: "Log in"
                enabled: !root._busy
                onClicked: root.greeter.submit()
            }
        }

        // ── The state of the account, as values ─────────────────────────────
        // The time that a locked account stays locked, and the attempts that stay before a lock.
        Row {
            anchors.horizontalCenter: root._left ? undefined : parent.horizontalCenter
            visible: !root._all && (root._locked || (root.greeter.phase === "error" && root.greeter.attemptsLeft >= 0))
            spacing: Metrics.gap

            Chip {
                visible: root._locked
                iconName: "lock"
                tone: "danger"
                text: Math.ceil(root.greeter.lockedFor / 60) + " min"

                Accessible.name: "Account locked, " + text
            }

            Chip {
                visible: !root._locked
                iconName: "warning"
                tone: "warning"
                text: root.greeter.attemptsLeft === 1 ? "1 attempt left" : root.greeter.attemptsLeft + " attempts left"
            }
        }

        // ── The message of PAM, with its own text ───────────────────────────
        InlineMessage {
            width: parent.width
            visible: !root._all && root.greeter.message !== ""
            kind: root.greeter.messageKind === "error" ? "error" : "info"
            text: root.greeter.message
        }
    }
}
