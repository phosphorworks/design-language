// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A browser of items that the user picks, adds and imports. The content is Snapping, Layouts. The
// templates and the library of shaders, sets and presets are the same kind of page.
Item {
    id: root

    property string variant
    property string page

    // The same page shows the layouts, the algorithms and the templates.
    readonly property string noun: page === "tiling-algorithms" ? "algorithm" : page === "scrolling-templates" ? "template" : "layout"

    readonly property var _layouts: [
        {
            "name": "Wide left",
            "mine": false,
            "windows": [[0, 0, 0.62, 1], [0.62, 0, 0.38, 0.5], [0.62, 0.5, 0.38, 0.5]]
        },
        {
            "name": "Columns",
            "mine": false,
            "windows": [[0, 0, 0.34, 1], [0.34, 0, 0.33, 1], [0.67, 0, 0.33, 1]]
        },
        {
            "name": "Focus",
            "mine": false,
            "windows": [[0, 0, 0.2, 1], [0.2, 0, 0.6, 1], [0.8, 0, 0.2, 1]]
        },
        {
            "name": "Grid",
            "mine": false,
            "windows": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
        },
        {
            "name": "Streaming",
            "mine": true,
            "windows": [[0, 0, 0.75, 0.75], [0.75, 0, 0.25, 1], [0, 0.75, 0.75, 0.25]]
        },
        {
            "name": "Code and docs",
            "mine": true,
            "windows": [[0, 0, 0.55, 1], [0.55, 0, 0.45, 0.65], [0.55, 0.65, 0.45, 0.35]]
        }
    ]
    readonly property var _algorithms: [
        {
            "name": "Main and stack",
            "mine": false,
            "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
        },
        {
            "name": "Binary split",
            "mine": false,
            "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.25, 0.5], [0.75, 0.5, 0.25, 0.5]]
        },
        {
            "name": "Main in the center",
            "mine": false,
            "windows": [[0, 0, 0.25, 1], [0.25, 0, 0.5, 1], [0.75, 0, 0.25, 1]]
        },
        {
            "name": "Rows",
            "mine": false,
            "windows": [[0, 0, 1, 0.333], [0, 0.333, 1, 0.334], [0, 0.667, 1, 0.333]]
        },
        {
            "name": "Monocle",
            "mine": false,
            "windows": [[0, 0, 1, 1]]
        },
        {
            "name": "My deck",
            "mine": true,
            "windows": [[0, 0, 0.8, 1], [0.8, 0, 0.1, 1], [0.9, 0, 0.1, 1]]
        }
    ]
    readonly property var _templates: [
        {
            "name": "Thirds",
            "mine": false,
            "windows": [[0, 0, 0.333, 1], [0.333, 0, 0.334, 1], [0.667, 0, 0.333, 1]]
        },
        {
            "name": "Halves",
            "mine": false,
            "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]]
        },
        {
            "name": "Wide and side",
            "mine": true,
            "windows": [[0, 0, 0.67, 1], [0.67, 0, 0.33, 1]]
        }
    ]
    readonly property var layouts: noun === "algorithm" ? _algorithms : noun === "template" ? _templates : _layouts
    readonly property var shown: variant === "empty" ? [] : layouts

    Row {
        id: tools

        spacing: Metrics.gap

        SearchField {
            width: 240
            placeholderText: "Search " + root.noun + "s"
            text: root.variant === "empty" ? "ultrawide" : ""
        }

        Segmented {
            anchors.verticalCenter: parent.verticalCenter
            label: "Show"
            options: [
                {
                    "value": "all",
                    "text": "All"
                },
                {
                    "value": "included",
                    "text": "Included"
                },
                {
                    "value": "mine",
                    "text": "Mine"
                }
            ]
            value: "all"
        }
    }

    Row {
        id: actions

        anchors.right: parent.right
        anchors.verticalCenter: tools.verticalCenter
        spacing: Metrics.gap

        Button {
            text: "Import"
            flat: true
        }

        Button {
            text: "New " + root.noun
            highlighted: true
        }
    }

    // How the items are put in groups and in which sequence.
    Row {
        id: arrange

        readonly property var groups: ({
                "layout": ["Shape of the screen", "Number of zones", "Automatic or by hand", "Source", "Hidden or not", "None"],
                "algorithm": ["Capability", "Source", "Hidden or not", "None"],
                "template": ["Source", "None"]
            })[root.noun]

        anchors.top: tools.bottom
        anchors.topMargin: Metrics.space12
        spacing: Metrics.gap

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "Group"
            color: Theme.muted
        }

        ComboBox {
            width: 150
            model: arrange.groups
            currentIndex: arrange.groups.length - 1
            Accessible.name: "Group by"
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: Metrics.space8
            text: "Sort"
            color: Theme.muted
        }

        ComboBox {
            width: 150
            model: ["Name", root.noun === "template" ? "Number of widths" : "Number of zones", "Priority"]
            Accessible.name: "Sort by"
        }

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "arrowUp"
            text: "Sort from A to Z"
        }

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "filter"
            text: root.noun === "algorithm" ? "Filter of the algorithms" : root.noun === "template" ? "Filter of the templates" : "Filter of the layouts"
            color: root.variant === "filter" ? Theme.accent : Theme.muted
        }
    }

    Grid {
        id: grid

        anchors.top: arrange.bottom
        anchors.topMargin: Metrics.space20
        width: parent.width
        columns: 3
        spacing: Metrics.gapLoose
        visible: root.shown.length > 0

        Repeater {
            model: root.shown

            Rectangle {
                id: card

                required property int index
                required property var modelData
                readonly property bool selected: index === 0

                width: (grid.width - 2 * grid.spacing) / 3
                height: preview.height + 2 * Metrics.space12 + Metrics.lineRow + Metrics.space8
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: selected ? 1.5 : 0
                border.color: Theme.accent

                Accessible.role: Accessible.Button
                Accessible.name: modelData.name

                LayoutPreview {
                    id: preview

                    x: Metrics.space12
                    y: Metrics.space12
                    width: parent.width - 2 * Metrics.space12
                    height: width * 9 / 16
                    windowColor: Theme.field
                    windows: card.modelData.windows.map((w, i) => ({
                                "x": w[0],
                                "y": w[1],
                                "w": w[2],
                                "h": w[3],
                                "focused": card.selected && i === 0
                            }))
                }

                Text {
                    x: Metrics.space12
                    anchors.top: preview.bottom
                    anchors.topMargin: Metrics.space8
                    width: parent.width - 2 * Metrics.space12 - (mark.visible ? mark.width + Metrics.space8 : 0)
                    text: card.modelData.name
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textRow
                    font.weight: card.selected ? Metrics.weightStrong : Metrics.weightBody
                }

                Icon {
                    id: mark

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space12
                    anchors.top: preview.bottom
                    anchors.topMargin: Metrics.space8
                    visible: card.selected
                    name: "check"
                    size: Metrics.iconSmall
                    color: Theme.accent
                }
            }
        }
    }

    EmptyState {
        anchors.top: arrange.bottom
        width: parent.width
        height: 280
        visible: root.variant === "empty"
        iconName: "search"
        text: "No " + root.noun + " has the name \"ultrawide\""
    }

    DropZone {
        anchors.top: grid.bottom
        anchors.topMargin: Metrics.space20
        width: parent.width
        visible: root.variant === "import"
        text: (root.noun === "algorithm" ? "Drop an " : "Drop a ") + root.noun + " file"

        Row {
            spacing: Metrics.gap

            Button {
                text: "Import"
            }

            Button {
                text: "Open the folder"
            }
        }
    }

    // The menu of a layout, open on a layout of the user.
    OpenMenu {
        x: grid.x + 1.3 * (grid.width + grid.spacing) / 3
        y: grid.y + 40
        visible: root.variant === "menu"
        entries: [
            {
                "text": "Edit in Mullion",
                "icon": "edit",
                "current": true
            },
            {
                "text": "Edit on DP-1"
            },
            {
                "text": "Edit on DP-2"
            },
            {
                "line": true
            },
            {
                "text": "Open in the text editor"
            },
            {
                "line": true
            },
            {
                "text": "Set as default"
            },
            {
                "text": "Not in the drag selector",
                "icon": "eyeOff"
            },
            {
                "text": "New windows go to an empty zone"
            },
            {
                "text": "Shape of the screen"
            },
            {
                "line": true
            },
            {
                "text": "Duplicate",
                "icon": "copy"
            },
            {
                "text": "Export"
            },
            {
                "text": "Delete",
                "icon": "trash"
            }
        ]
    }

    // The filter of the layouts, open below its button.
    OpenMenu {
        x: arrange.x + arrange.width - Metrics.controlHeight
        y: arrange.y + arrange.height + Metrics.space6
        visible: root.variant === "filter"
        entries: [
            {
                "text": "Included",
                "checked": true,
                "current": true
            },
            {
                "text": "Mine",
                "checked": true
            },
            {
                "line": true
            },
            {
                "text": "All screens",
                "checked": true
            },
            {
                "text": "Standard (16:9)",
                "checked": true
            },
            {
                "text": "Ultrawide (21:9)",
                "checked": true
            },
            {
                "text": "Super ultrawide (32:9)",
                "checked": true
            },
            {
                "text": "Portrait (9:16)",
                "checked": true
            },
            {
                "line": true
            },
            {
                "text": "Automatic",
                "checked": true
            },
            {
                "text": "By hand",
                "checked": true
            },
            {
                "line": true
            },
            {
                "text": "Hidden layouts",
                "checked": false
            }
        ]
    }
}
