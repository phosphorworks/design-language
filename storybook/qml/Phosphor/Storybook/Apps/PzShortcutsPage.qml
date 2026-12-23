// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The one table of shortcuts, for all apps. A row has the name of an action and its keys. The filter shows the shortcuts
// of one subject, and the search finds an action or its keys. ActionNames has the actions.
//
// A shortcut of Phosphor can also start a command, and it has more settings, so its row opens. The variant selects a
// state: "capture", "conflict", "new", "none", or the name of a subject.
Column {
    id: root

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    readonly property bool phosphor: modules.includes("phosphor")
    // Phosphor owns the workspaces and starts the apps, so these shortcuts of placement are only on Plasma.
    readonly property var _plasmaOnly: ["OpenSettings", "OpenEditor"].concat(ActionNames.placement.find(group => group.text === "Workspaces").rows.map(row => row[0]))
    readonly property var groups: {
        const own = (groups, source) => groups.map(group => ({
                        "text": group.text,
                        "source": source,
                        "rows": group.rows.filter(row => !phosphor || !_plasmaOnly.includes(row[0])).map(row => ({
                                    "id": row[0],
                                    "text": row[1],
                                    "keys": row[2]
                                }))
                    }));
        const placement = own(ActionNames.placement, "").filter(group => !["Snapping", "Tiling", "Scrolling"].includes(group.text) || modes.includes(group.text.toLowerCase())).filter(group => group.rows.length > 0);
        return [].concat(phosphor ? own(ActionNames.phosphor, "Phosphor") : [], placement, modules.includes("mullion") ? own(ActionNames.mullion, "") : [], modules.includes("afterglow") ? own(ActionNames.terminal, "Terminal") : []);
    }
    readonly property var subjects: ["All subjects"].concat(phosphor ? ["Commands", "Mouse and switches"] : [], groups.filter(group => group.source !== "Terminal").map(group => group.text), modules.includes("afterglow") ? ["Terminal"] : [])
    property string subject: subjects.find(name => name.toLowerCase() === variant) ?? "All subjects"
    readonly property var shown: variant === "none" ? [] : groups.filter(group => subject === "All subjects" || group.text === subject || group.source === subject)

    function _is(name: string): bool {
        return phosphor && variant !== "none" && (subject === "All subjects" || subject === name);
    }

    spacing: Metrics.gapSection

    Item {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: search.height

        SearchField {
            id: search

            width: 240
            placeholderText: "Search an action or a key"
            text: root.variant === "none" ? "Meta+F19" : ""
        }

        ComboBox {
            anchors.left: search.right
            anchors.leftMargin: Metrics.gap
            anchors.verticalCenter: search.verticalCenter
            model: root.subjects
            currentIndex: Math.max(0, root.subjects.indexOf(root.subject))
            onActivated: root.subject = currentText
            Accessible.name: "Subject"
        }

        Button {
            anchors.right: parent.right
            anchors.verticalCenter: search.verticalCenter
            visible: root.phosphor
            text: "New shortcut"
        }
    }

    InlineMessage {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.variant === "conflict"
        kind: "error"
        text: "Meta+Alt+[ has two actions: Previous layout, and Focus left"

        Button {
            text: "Show"
        }
    }

    EmptyState {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 280
        visible: root.variant === "none"
        iconName: "search"
        text: "No action has these keys"
    }

    // The editor of a shortcut that the user adds.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.variant === "new"
        text: "New shortcut"

        trailing: Row {
            spacing: Metrics.space8

            Button {
                flat: true
                text: "Cancel"
            }

            Button {
                highlighted: true
                text: "Add"
                Accessible.name: "Add the shortcut"
            }
        }

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Starts"

                Segmented {
                    label: "Starts"
                    options: ["An action", "A command"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "A command"
                }
            }

            SettingRow {
                text: "Command"

                TextField {
                    width: 280
                    height: Metrics.controlHeight
                    text: "afterglow --class notes"
                    Accessible.name: "Command"
                }
            }

            SettingRow {
                text: "Keys"

                ShortcutField {
                    label: "Keys"
                    capturing: true
                }
            }

            KeyOptions {}
        }
    }

    // The settings of a shortcut of Phosphor.
    component KeyOptions: Column {
        id: options

        property var on: []

        width: parent ? parent.width : 0

        Repeater {
            model: ["Also on the lock screen", "Repeat while you hold it", "When you release the keys", "Before the app gets the keys"]

            SettingRow {
                required property string modelData

                text: modelData

                Switch {
                    checked: options.on.includes(parent.parent.modelData)
                    Accessible.name: parent.parent.modelData
                }
            }
        }

        SettingRow {
            text: "Only in the mode of the keys"

            ComboBox {
                model: ["Normal", "Resize"]
                Accessible.name: "Only in the mode of the keys"
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root._is("Commands")
        text: "Commands"
        source: "Phosphor"

        SettingGroup {
            width: parent.width

            Repeater {
                model: [["Afterglow", "Meta+Return", []], ["grim - | wl-copy", "Print", ["Also on the lock screen"]], ["Mode of the keys: Resize", "Meta+R", []]]

                ExpandRow {
                    id: command

                    required property int index
                    required property var modelData

                    text: modelData[0]
                    expanded: index === 1 && root.subject === "Commands"

                    trailing: Row {
                        spacing: Metrics.space8

                        ShortcutField {
                            anchors.verticalCenter: parent.verticalCenter
                            label: command.modelData[0]
                            sequence: command.modelData[1]
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Remove " + command.modelData[0]
                        }
                    }

                    KeyOptions {
                        on: command.modelData[2]
                    }
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root._is("Mouse and switches")
        text: "Mouse and switches"
        source: "Phosphor"

        SettingGroup {
            width: parent.width

            Repeater {
                model: [["Move the window", "Meta+Left"], ["Change the size of the window", "Meta+Right"], ["Next workspace", "Meta+Wheel down"], ["Previous workspace", "Meta+Wheel up"], ["Turn off the screen of the laptop", "Lid closed"]]

                SettingRow {
                    id: mouse

                    required property var modelData

                    text: modelData[0]

                    ShortcutField {
                        label: mouse.modelData[0]
                        sequence: mouse.modelData[1]
                    }
                }
            }
        }
    }

    Repeater {
        model: root.shown

        SettingSection {
            id: group

            required property int index
            required property var modelData

            width: Math.min(root.width, Metrics.pageWidth)
            text: modelData.text
            source: modelData.source

            SettingGroup {
                width: parent.width

                // The keys that start a sequence in the terminal, for example Ctrl+A and then C.
                Repeater {
                    model: group.modelData.source === "Terminal" && root.shown.findIndex(part => part.source === "Terminal") === group.index ? 1 : 0

                    SettingRow {
                        text: "Leader"

                        ShortcutField {
                            label: "Leader"
                        }
                    }
                }

                Repeater {
                    model: group.modelData.rows

                    SettingRow {
                        id: row

                        required property int index
                        required property var modelData
                        readonly property bool changed: root.variant === "capture" && modelData.id === "NextLayout"

                        text: modelData.text
                        modified: changed

                        ShortcutField {
                            label: row.modelData.text
                            sequence: row.changed ? "Meta+Alt+Right" : root.variant === "conflict" && row.modelData.id === "FocusZoneLeft" ? "Meta+Alt+[" : row.modelData.keys
                            capturing: root.variant === "capture" && row.modelData.id === "ToggleLayoutLock"
                        }
                    }
                }
            }
        }
    }
}
