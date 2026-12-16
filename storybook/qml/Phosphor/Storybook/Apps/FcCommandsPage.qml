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
            "keys": "Meta+Return",
            "command": "afterglow",
            "locked": false,
            "repeat": false
        },
        {
            "keys": "Meta+D",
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
        }
    ]

    spacing: Metrics.gapSection

    Item {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: Math.max(searchField.implicitHeight, addButton.implicitHeight)

        SearchField {
            id: searchField

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 240
            placeholderText: "Search commands"
        }

        Button {
            id: addButton

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            highlighted: true
            text: "Add command"
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Commands"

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
                            text: "When locked"
                            iconName: "lock"
                            tone: "accent"
                        }

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.modelData.repeat
                            text: "Repeat"
                            tone: "neutral"
                        }

                        ShortcutField {
                            anchors.verticalCenter: parent.verticalCenter
                            label: row.modelData.command
                            sequence: row.modelData.keys
                        }
                    }
                }
            }
        }
    }
}
