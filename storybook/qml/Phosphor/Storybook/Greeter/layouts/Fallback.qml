// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The safe layout. The greeter shows it when a layout or a theme of a mod does not load. Thus a
// mod with an error never keeps a user out.
//
// It uses nothing that a mod can replace: no registry, no slot, no picture, no palette and no
// shader. It has a field for the user name, the prompt, the sessions and the power actions. The
// message names the mod that did not load.
Item {
    id: layout

    property GreeterModel greeter
    // The name of the mod that did not load.
    property string failedName
    readonly property bool _busy: greeter.phase === "checking" || greeter.phase === "open"

    function takeFocus() {
        field.forceActiveFocus();
    }

    Component.onCompleted: field.text = greeter.draft

    Connections {
        target: layout.greeter

        function onDraftChanged() {
            if (field.text !== layout.greeter.draft)
                field.text = layout.greeter.draft;
        }
    }

    Column {
        anchors.centerIn: parent
        width: Math.min(400, parent.width - 2 * Metrics.pageMargin)
        spacing: Metrics.gapLoose

        InlineMessage {
            width: parent.width
            kind: "warning"
            text: "The layout \"" + layout.failedName + "\" did not load."
        }

        // The ground is the solid surface and not the glass of the shell: the safe layout uses no
        // material.
        Rectangle {
            width: parent.width
            height: form.implicitHeight + 2 * Metrics.padCard
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Column {
                id: form

                x: Metrics.padCard
                y: Metrics.padCard
                width: parent.width - 2 * Metrics.padCard
                spacing: Metrics.gapLoose

                InputField {
                    width: parent.width
                    placeholderText: "User name"
                    text: layout.greeter.account ? layout.greeter.account.name : layout.greeter.typedName
                    enabled: !layout._busy
                    onTextEdited: {
                        layout.greeter.entry = "name";
                        layout.greeter.typedName = text;
                    }
                    onAccepted: field.forceActiveFocus()
                }

                InputField {
                    id: field

                    width: parent.width
                    placeholderText: layout.greeter.prompt.text
                    echoMode: layout.greeter.prompt.kind === "secret" ? TextInput.Password : TextInput.Normal
                    enabled: !layout._busy && layout.greeter.phase !== "locked"
                    onTextEdited: layout.greeter.draft = text
                    onAccepted: layout.greeter.submit()

                    Spinner {
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space12
                        anchors.verticalCenter: parent.verticalCenter
                        visible: layout.greeter.phase === "checking"
                    }
                }

                Segmented {
                    label: "Session"
                    options: layout.greeter.sessions.map((session, index) => ({
                                "value": index,
                                "text": session.name
                            }))
                    value: layout.greeter.session
                    onPicked: value => layout.greeter.session = value
                }

                Item {
                    width: parent.width
                    height: login.height

                    Row {
                        spacing: Metrics.gap

                        PushButton {
                            flat: true
                            text: "Restart"
                            onClicked: layout.greeter.powerChosen("Restart")
                        }
                        PushButton {
                            flat: true
                            text: "Shut down"
                            onClicked: layout.greeter.powerChosen("Shut down")
                        }
                    }

                    PushButton {
                        id: login

                        anchors.right: parent.right
                        highlighted: true
                        text: "Log in"
                        enabled: !layout._busy
                        onClicked: layout.greeter.submit()
                    }
                }
            }
        }
    }
}
