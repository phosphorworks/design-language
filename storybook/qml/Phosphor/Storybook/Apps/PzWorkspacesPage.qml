// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The workspaces. The second tab has a list of workspaces with names. A row has the name, the
// screen and the shortcut of one workspace, and the user moves a row by its handle.
//
// The page belongs to the placement module. On Plasma, the module of PlasmaZones adds the section
// for KWin to it. The variant "broken" shows that section when it did not load.
Column {
    id: root

    property string variant
    property string tab
    property var modules: ["placement", "plasmazones"]

    readonly property bool named: tab === "Named workspaces"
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

    PzSettingsPage {
        width: parent.width
        visible: !root.named
        variant: root.variant
        content: PlacementPages.pages["workspaces/Behavior"]
    }

    PzSettingsPage {
        width: parent.width
        visible: !root.named && root.modules.includes("phosphor")
        content: PhosphorPages.pages["workspaces/Behavior"]
        modules: root.modules
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: !root.named && root.modules.includes("plasmazones")
        text: "KWin"
        source: "PlasmaZones"

        SettingGroup {
            width: parent.width
            visible: root.variant !== "broken"

            SettingRow {
                text: "Replace KWin desktop shortcuts"

                Switch {
                    checked: true
                    Accessible.name: "Replace KWin desktop shortcuts"
                }
            }

            SettingRow {
                text: "KWin gives each screen its own desktops"

                Button {
                    text: "Turn On KWin Setting"
                    Accessible.name: "Turn on the desktops of KWin for each screen"
                }
            }
        }

        // The other sections of the page work when one section does not load.
        InlineMessage {
            width: parent.width
            visible: root.variant === "broken"
            kind: "error"
            text: "These settings did not load."

            Button {
                text: "Try again"
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.named && root.workspaces.length > 0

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
                        text: "Pinned"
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
                    text: "Monitor"

                    ComboBox {
                        width: 200
                        model: ["Any monitor", "DP-1", "DP-2"]
                        currentIndex: workspace.modelData.screen
                        Accessible.name: "Monitor of " + workspace.modelData.name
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
                    text: "Focus shortcut"

                    ShortcutField {
                        label: "Focus shortcut of " + workspace.modelData.name
                        sequence: workspace.modelData.keys
                    }
                }

                SettingRow {
                    text: "Move window shortcut"

                    ShortcutField {
                        label: "Move window shortcut of " + workspace.modelData.name
                    }
                }
            }
        }
    }

    // A new workspace starts with a name and a monitor.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.named
        text: "Add named workspace"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Workspace name"

                Row {
                    spacing: Metrics.space8

                    TextField {
                        height: Metrics.controlHeight
                        anchors.verticalCenter: parent.verticalCenter
                        width: 170
                        text: root.variant === "taken" ? "Code" : ""
                        Accessible.name: "Workspace name"
                    }

                    ComboBox {
                        anchors.verticalCenter: parent.verticalCenter
                        model: ["Any monitor", "DP-1", "DP-2"]
                        Accessible.name: "Monitor"
                    }

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        enabled: root.variant === "taken" ? false : true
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
            text: "Another workspace already uses that name."
        }
    }

    EmptyState {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 200
        visible: root.named && root.workspaces.length === 0
        iconName: "scrolling"
        text: "No named workspaces"
    }
}
