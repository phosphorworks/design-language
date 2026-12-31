// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dialogs of the pages of Afterglow. `variant` selects one.
// "patterns" shows the patterns of the link hints, and "sources" shows the sources of the packages.
// Both take the endings "-new", "-mistake" and "-empty".
// "approve", "approve-many" and "approve-update" show the permissions of a package, before it is on.
//
// The two lists are one dialog. An entry is one line, and "Save" takes the list when no entry has a mistake. "Allow"
// has no accent, because a package asks for something. Return and Escape refuse.
Item {
    id: root

    property string variant: "patterns"

    readonly property string kind: variant.split("-")[0]
    readonly property string step: variant.split("-")[1] ?? ""

    implicitWidth: loader.width
    implicitHeight: loader.height

    Loader {
        id: loader

        sourceComponent: root.kind === "approve" ? approveDialog : listDialog
    }

    Component {
        id: listDialog

        DialogCard {
            id: card

            readonly property bool isPatterns: root.kind === "patterns"
            readonly property string addText: isPatterns ? "Add pattern" : "Add source"
            // Each entry has `text`, and `action` with `command` or `name`. `problem` is the cause of a mistake.
            property var entries: {
                const lists = {
                    "patterns": [
                        {
                            "text": "[\\w.@+-]*/[\\w.@+-/]+(:\\d+)?",
                            "action": 0
                        },
                        {
                            "text": "\\b[0-9a-f]{7,40}\\b",
                            "action": 2,
                            "command": "git show"
                        }
                    ],
                    "sources": [
                        {
                            "text": "https://raw.githubusercontent.com/phosphorworks/afterglow-packages/main/index.json",
                            "name": "official"
                        },
                        {
                            "text": "https://packages.example.org/afterglow/index.json",
                            "name": "example"
                        }
                    ]
                };
                const mistakes = {
                    "patterns": {
                        "text": "(TICKET-\\d+",
                        "action": 1,
                        "problem": "The pattern has a mistake: missing closing parenthesis"
                    },
                    "sources": {
                        "text": "http://packages.example.net/index.json",
                        "name": "nightly",
                        "problem": "Use an address that starts with https: or file:"
                    }
                };
                const blank = {
                    "text": "",
                    "name": "",
                    "action": 0
                };
                const list = lists[root.kind];
                return root.step === "empty" ? [] : root.step === "mistake" ? list.concat([mistakes[root.kind]]) : root.step === "new" ? list.concat([blank]) : list;
            }

            // The last line has the keyboard.
            property bool isAdding: root.step === "new" || root.step === "mistake"
            // Counts the typed changes. They go into the entries as they are, because a new list makes all lines again.
            property int typed: 0

            function add(): void {
                isAdding = true;
                entries = entries.concat([
                    {
                        "text": "",
                        "name": "",
                        "action": 0
                    }
                ]);
            }

            function change(index: int, part: var): void {
                entries = entries.map((entry, i) => i === index ? Object.assign({}, entry, part) : entry);
            }

            function type(index: int, part: var): void {
                Object.assign(entries[index], part);
                typed++;
            }

            width: 640
            title: isPatterns ? "Patterns of link hints" : "Package sources"
            acceptText: "Save"
            acceptEnabled: typed >= 0 && entries.every(entry => entry.text !== "" && !entry.problem)

            EmptyState {
                width: parent.width
                visible: card.entries.length === 0
                iconName: card.isPatterns ? "link" : "package"
                text: card.isPatterns ? "No patterns" : "No package sources"

                Button {
                    text: card.addText
                    onClicked: card.add()
                }
            }

            Column {
                width: parent.width
                visible: card.entries.length > 0
                spacing: Metrics.space8

                Repeater {
                    model: card.entries

                    Column {
                        id: entry

                        required property int index
                        required property var modelData
                        readonly property string problem: card.typed >= 0 ? card.entries[index]?.problem ?? "" : ""

                        width: parent.width

                        Row {
                            id: line

                            readonly property int index: entry.index
                            readonly property var modelData: entry.modelData
                            readonly property bool hasCommand: card.isPatterns && modelData.action === 2

                            width: parent.width
                            spacing: Metrics.space8

                            TextField {
                                id: name

                                visible: !card.isPatterns
                                width: 120
                                height: Metrics.controlHeight
                                text: line.modelData.name ?? ""
                                placeholderText: "Name"
                                onTextEdited: card.type(line.index, {
                                    "name": text
                                })
                                Accessible.name: "Name of source " + (line.index + 1)
                            }

                            TextField {
                                id: field

                                width: line.width - remove.width - Metrics.space8 - (card.isPatterns ? action.width + Metrics.space8 + (line.hasCommand ? command.width + Metrics.space8 : 0) : 120 + Metrics.space8)
                                height: Metrics.controlHeight
                                font.family: Metrics.fontMono
                                text: line.modelData.text
                                // A long text starts at its start.
                                Component.onCompleted: cursorPosition = 0
                                errorText: entry.problem
                                placeholderText: card.isPatterns ? "Regular expression" : "Address of index.json"
                                onTextEdited: card.type(line.index, {
                                    "text": text,
                                    "problem": ""
                                })
                                Accessible.name: (card.isPatterns ? "Pattern " : "Address of source ") + (line.index + 1)

                                Timer {
                                    interval: 100
                                    running: card.isAdding && line.index === card.entries.length - 1
                                    onTriggered: (!card.isPatterns && name.text === "" ? name : field).forceActiveFocus(Qt.TabFocusReason)
                                }
                            }

                            ComboBox {
                                id: action

                                visible: card.isPatterns
                                width: 130
                                model: ["Copy", "Open", "Command"]
                                currentIndex: line.modelData.action ?? 0
                                Accessible.name: "Action of pattern " + (line.index + 1)
                                onActivated: index => card.change(line.index, {
                                        "action": index
                                    })
                            }

                            TextField {
                                id: command

                                visible: line.hasCommand
                                width: 150
                                height: Metrics.controlHeight
                                font.family: Metrics.fontMono
                                text: line.modelData.command ?? ""
                                placeholderText: "Command"
                                onTextEdited: card.type(line.index, {
                                    "command": text
                                })
                                Accessible.name: "Command of pattern " + (line.index + 1)
                            }

                            IconButton {
                                id: remove

                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "close"
                                text: (card.isPatterns ? "Remove pattern " : "Remove source ") + (line.index + 1)
                                onClicked: card.entries = card.entries.filter((other, i) => i !== line.index)
                            }
                        }

                        // The place for the box with the cause of a mistake.
                        Item {
                            width: 1
                            height: Metrics.controlHeight + Metrics.space8
                            visible: entry.problem !== ""
                        }
                    }
                }

                Button {
                    text: card.addText
                    onClicked: card.add()
                }
            }
        }
    }

    Component {
        id: approveDialog

        DialogCard {
            id: approve

            // Each permission has its meaning in Afterglow, and the reason that the package gives.
            readonly property var few: [
                {
                    "text": "Runs programs",
                    "reason": "Runs git to read the state of the repository"
                },
                {
                    "text": "Reads files",
                    "reason": "Watches the files of the repository for a change"
                }
            ]
            readonly property var many: [
                {
                    "text": "Reads the text of panes and the commands that you run",
                    "reason": "Reads the screen of agent panes to find their state and their subagents"
                },
                {
                    "text": "Types into panes",
                    "reason": "Types the answers of triage into a pane, review comments, and Ctrl+C to stop an agent"
                },
                {
                    "text": "Runs programs",
                    "reason": "Runs git, gh and ssh, and opens the Fleet Deck and diff overlays"
                },
                {
                    "text": "Reads files",
                    "reason": "Watches the file with the open tasks"
                },
                {
                    "text": "Opens links and writes the clipboard",
                    "reason": "Opens pull requests in your browser, and copies changed file paths"
                },
                {
                    "text": "Starts, shows and ends mux sessions",
                    "reason": "Shows, attaches, detaches and ends the mux sessions of agents"
                },
                {
                    "text": "Starts agent sessions",
                    "reason": "Starts agent sessions when you turn on the agent_sessions option"
                },
                {
                    "text": "Has commands that programs on remote hosts can run",
                    "reason": "Lets the agent hooks on remote hosts report the state of their agents"
                }
            ]
            readonly property var update: few.concat([
                {
                    "text": "Opens links and writes the clipboard",
                    "reason": "Opens the page of a commit in your browser",
                    "isNew": true
                }
            ])

            width: 520
            defaultAnswer: "reject"
            title: root.step === "many" ? "Turn on Agent Fleet?" : "Turn on Git status?"
            text: root.step === "update" ? "The new version asks for one more permission." : "The package asks for these permissions."
            acceptText: "Allow"
            rejectText: "Cancel"

            // A long list scrolls, so the warnings stay in view.
            Flickable {
                id: view

                width: parent.width
                height: Math.min(contentHeight, 440)
                contentHeight: list.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    policy: view.contentHeight > view.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
                }

                Column {
                    id: list

                    width: parent.width - (view.contentHeight > view.height ? Metrics.space16 : 0)
                    spacing: Metrics.space12

                    Repeater {
                        model: root.step === "many" ? approve.many : root.step === "update" ? approve.update : approve.few

                        Column {
                            id: permission

                            required property var modelData

                            width: parent.width
                            spacing: Metrics.space2

                            Row {
                                spacing: Metrics.space8

                                Text {
                                    id: meaning

                                    text: permission.modelData.text
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textBody
                                    font.weight: Metrics.weightStrong
                                }

                                Chip {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: permission.modelData.isNew === true
                                    text: "New"
                                }
                            }

                            Text {
                                width: parent.width
                                text: permission.modelData.reason
                                wrapMode: Text.Wrap
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }
                }
            }

            InlineMessage {
                width: parent.width
                kind: "warning"
                text: "This package can run any program as you."
            }

            InlineMessage {
                width: parent.width
                visible: root.step === "many"
                kind: "warning"
                text: "This package can send what you type and see to another place."
            }
        }
    }
}
