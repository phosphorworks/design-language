// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The Named workspaces tab of Workspaces. A row has the name, the screen and the shortcuts of one workspace, and the
// user moves a row by its handle.
Column {
    id: root

    property string variant
    property string tab
    readonly property var workspaces: variant === "empty" ? [] : [
        {
            "name": "Code",
            "screen": 1,
            "keys": "Meta+Ctrl+1"
        },
        {
            "name": "Web",
            "screen": 1,
            "keys": "Meta+2"
        },
        {
            "name": "Chat",
            "screen": 2,
            "keys": "Meta+3"
        },
        {
            "name": "Music",
            "screen": 0,
            "keys": ""
        }
    ]

    spacing: Metrics.gapSection

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.workspaces.length > 0

        Repeater {
            model: root.workspaces

            ExpandRow {
                id: workspace

                required property int index
                required property var modelData

                text: modelData.name
                expanded: index === 0
                movable: true

                trailing: Row {
                    spacing: Metrics.space8

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: workspace.modelData.screen > 0
                        text: ["", "DP-1", "DP-2"][workspace.modelData.screen]
                        iconName: "pin"
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "close"
                        text: "Remove " + workspace.modelData.name
                    }
                }

                SettingRow {
                    text: "Name"

                    TextField {
                        height: Metrics.controlHeight
                        width: 200
                        text: workspace.modelData.name
                        Accessible.name: "Name of workspace " + (workspace.index + 1)
                    }
                }

                SettingRow {
                    text: "Screen"

                    ComboBox {
                        width: 200
                        model: ["Any screen", "DP-1", "DP-2"]
                        currentIndex: workspace.modelData.screen
                        Accessible.name: "Screen of " + workspace.modelData.name
                    }
                }

                SettingRow {
                    text: "Position"

                    SpinBox {
                        width: 160
                        from: 0
                        to: 20
                        value: 0
                        textFromValue: value => value === 0 ? "Automatic" : String(value)
                        Accessible.name: "Position of " + workspace.modelData.name
                    }
                }

                SettingRow {
                    text: "Go there"

                    ShortcutField {
                        label: "Go to " + workspace.modelData.name
                        sequence: workspace.modelData.keys
                    }
                }

                SettingRow {
                    text: "Move the window there"

                    ShortcutField {
                        label: "Move the window to " + workspace.modelData.name
                    }
                }
            }
        }
    }

    // A new workspace starts with a name and a screen.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "New workspace"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Name"

                Row {
                    spacing: Metrics.space8

                    TextField {
                        height: Metrics.controlHeight
                        anchors.verticalCenter: parent.verticalCenter
                        width: 170
                        text: root.variant === "taken" ? "Code" : ""
                        Accessible.name: "Name of the new workspace"
                    }

                    ComboBox {
                        anchors.verticalCenter: parent.verticalCenter
                        model: ["Any screen", "DP-1", "DP-2"]
                        Accessible.name: "Screen"
                    }

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        enabled: root.variant !== "taken"
                        text: "Add"
                        Accessible.name: "Add the workspace"
                    }
                }
            }
        }

        InlineMessage {
            width: parent.width
            visible: root.variant === "taken"
            kind: "error"
            text: "A different workspace has this name"
        }
    }

    EmptyState {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 200
        visible: root.workspaces.length === 0
        iconName: "scrolling"
        text: "No named workspaces"
    }
}
