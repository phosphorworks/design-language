// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// User command bindings in the Commands tab of Shortcuts. Each row shows the recorded key
// combination, the command, and lock screen or repeat behavior flags.
Column {
    id: root

    property string variant
    property string tab

    readonly property var commands: [
        {
            "keys": "Super+Return",
            "command": "afterglow",
            "locked": false,
            "repeat": false
        },
        {
            "keys": "Super+D",
            "command": "fuzzel",
            "locked": false,
            "repeat": false
        },
        {
            "keys": "XF86AudioRaiseVolume",
            "command": "wpctl set-volume @DEFAULT_SINK@ 5%+",
            "locked": true,
            "repeat": true
        },
        {
            "keys": "XF86AudioLowerVolume",
            "command": "wpctl set-volume @DEFAULT_SINK@ 5%-",
            "locked": true,
            "repeat": true
        },
        {
            "keys": "Print",
            "command": "grim -g \"$(slurp)\" - | wl-copy",
            "locked": false,
            "repeat": false
        },
        {
            "keys": "Super+R",
            "command": "Enter submap: resize",
            "locked": false,
            "repeat": false
        }
    ]

    spacing: Metrics.gapSection

    InlineMessage {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.variant === "action"
        text: "Active submap: resize"

        Button {
            text: "Reset"
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Add binding"

        trailing: Button {
            enabled: false
            text: "Add"
            Accessible.name: "Add the binding"
        }

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Trigger"

                Row {
                    spacing: Metrics.space8

                    TextField {
                        height: Metrics.controlHeight
                        anchors.verticalCenter: parent.verticalCenter
                        width: 200
                        placeholderText: "Super+Return"
                        Accessible.name: "Trigger"
                    }

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.variant === "record" ? "Press keys..." : "Record"
                    }
                }
            }

            SettingRow {
                text: "Submap (optional)"

                TextField {
                    height: Metrics.controlHeight
                    width: 200
                    Accessible.name: "Submap"
                }
            }

            SettingRow {
                text: "Type"

                Segmented {
                    label: "Type"
                    options: [
                        {
                            "value": "command",
                            "text": "Command"
                        },
                        {
                            "value": "action",
                            "text": "Compositor action"
                        }
                    ]
                    value: root.variant === "action" ? "action" : "command"
                }
            }

            SettingRow {
                visible: root.variant !== "action"
                text: "Command"

                TextField {
                    height: Metrics.controlHeight
                    width: 280
                    Accessible.name: "Command"
                }
            }

            SettingRow {
                visible: root.variant === "action"
                text: "Compositor action"

                ComboBox {
                    width: 280
                    model: ["Enter submap..."]
                    Accessible.name: "Compositor action"
                }
            }

            SettingRow {
                visible: root.variant === "action"
                text: "Submap to enter"

                TextField {
                    height: Metrics.controlHeight
                    width: 200
                    text: "resize"
                    Accessible.name: "Submap to enter"
                }
            }

            Repeater {
                model: ["Allow when locked", "Repeat", "On release", "Bypass inhibit"]

                SettingRow {
                    id: flag

                    required property string modelData

                    text: modelData

                    Switch {
                        Accessible.name: flag.modelData
                    }
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Configured bindings"

        SettingGroup {
            width: parent.width

            Repeater {
                model: root.commands

                SettingRow {
                    id: row

                    required property var modelData

                    text: modelData.command

                    Row {
                        spacing: Metrics.gap

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.modelData.locked
                            text: "locked"
                            iconName: "lock"
                            tone: "accent"
                        }

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.modelData.repeat
                            text: "repeat"
                            tone: "neutral"
                        }

                        ShortcutField {
                            anchors.verticalCenter: parent.verticalCenter
                            label: row.modelData.command
                            sequence: row.modelData.keys
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Remove " + row.modelData.command
                        }
                    }
                }
            }
        }
    }
}
