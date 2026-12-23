// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A table of shortcuts, with a search and a filter. The content is Shortcuts: one page for the
// shortcuts of each app that has a module. The filter has one part for each subject.
Column {
    id: root

    property string variant
    property var modules: ["placement", "plasmazones"]

    // A part of the actions of each mode. The app has more than one hundred.
    readonly property var groups: [
        {
            "text": "Layouts",
            "rows": [["Previous layout", "Meta+Alt+["], ["Next layout", "Meta+Alt+]"], ["Open layout picker", "Meta+Alt+Space"], ["Toggle layout lock", "Meta+Ctrl+L"], ["Cycle placement mode", "Meta+Shift+T"]]
        },
        {
            "text": "Snapping",
            "rows": [["Move window left", "Meta+Alt+Shift+Left"], ["Move window right", "Meta+Alt+Shift+Right"], ["Span window left", "Ctrl+Alt+Left"], ["Focus zone left", "Alt+Shift+Left"], ["Move window to empty zone", "Meta+Alt+Return"], ["Snap all windows to zones", "Meta+Ctrl+S"]]
        },
        {
            "text": "Tiling",
            "rows": [["Focus master window", "Meta+Shift+M"], ["Swap with master", "Meta+Shift+Return"], ["Increase master ratio", "Meta+Shift+L"], ["Decrease master ratio", "Meta+Shift+H"], ["Retile windows", "Meta+Ctrl+T"]]
        },
        {
            "text": "Scrolling",
            "rows": [["Focus first column", "Meta+Alt+Home"], ["Focus last column", "Meta+Alt+End"], ["Center column", "Meta+Alt+C"], ["Toggle tabbed column", "Meta+Alt+T"], ["Maximize column", "Meta+Alt+F"], ["Move window to floating", ""]]
        }
    ]

    spacing: Metrics.space20

    Flow {
        width: parent.width
        spacing: Metrics.gap

        SearchField {
            id: search

            width: 240
            placeholderText: "Search shortcuts"
        }

        // A Flow puts its items at the top of the line, so this item centers the filter.
        Item {
            width: filter.width
            height: search.height

            Segmented {
                id: filter

                anchors.verticalCenter: parent.verticalCenter
                label: "Show"
                options: [
                    {
                        "value": "all",
                        "text": "All"
                    },
                    {
                        "value": "layouts",
                        "text": "Layouts"
                    },
                    {
                        "value": "snapping",
                        "text": "Snapping"
                    },
                    {
                        "value": "tiling",
                        "text": "Tiling"
                    },
                    {
                        "value": "scrolling",
                        "text": "Scrolling"
                    },
                    {
                        "value": "workspaces",
                        "text": "Workspaces"
                    }
                ].concat(root.modules.includes("lambent") ? [
                    {
                        "value": "shell",
                        "text": "Shell"
                    }
                ] : []).concat(root.modules.includes("afterglow") ? [
                    {
                        "value": "terminal",
                        "text": "Terminal"
                    }
                ] : [])
                value: "all"
            }
        }
    }

    InlineMessage {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.variant === "conflict"
        kind: "error"
        text: "Meta+Alt+[ is the shortcut of two actions: Previous layout, and Focus zone left."

        Button {
            text: "Show"
        }
    }

    Repeater {
        model: root.groups

        SettingSection {
            id: group

            required property int index
            required property var modelData

            width: Math.min(root.width, Metrics.pageWidth)
            text: modelData.text

            SettingGroup {
                width: parent.width

                Repeater {
                    model: group.modelData.rows

                    SettingRow {
                        id: row

                        required property int index
                        required property var modelData

                        text: modelData[0]
                        modified: root.variant === "capture" && group.index === 0 && index === 1

                        ShortcutField {
                            label: row.modelData[0]
                            sequence: root.variant === "conflict" && row.modelData[0] === "Focus zone left" ? "Meta+Alt+[" : row.modelData[1]
                            capturing: root.variant === "capture" && group.index === 0 && row.index === 3
                        }
                    }
                }
            }
        }
    }
}
