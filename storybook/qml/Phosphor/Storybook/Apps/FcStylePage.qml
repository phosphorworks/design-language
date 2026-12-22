// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The style of the shell, a page of the Lambent module. The first tab has the look: the palette,
// the material and the shape. A palette is a picture of its colors, so the user sees it before
// the selection. The second tab has the presets. A preset is a set of values of the style with a
// name, and the user takes one with a press.
Column {
    id: root

    property string variant
    property string tab

    readonly property bool presets: tab === "Presets"
    readonly property var palettes: [
        {
            "text": "Spectrum",
            "colors": [Theme.blue, Theme.cyan, Theme.purple, Theme.rose]
        },
        {
            "text": "Wallpaper",
            "colors": [Theme.purple, Theme.blue, Theme.cyan, Theme.green]
        },
        {
            "text": "Ember",
            "colors": [Theme.rose, Theme.amber, Theme.purple, Theme.blue]
        },
        {
            "text": "Moss",
            "colors": [Theme.green, Theme.cyan, Theme.amber, Theme.blue]
        }
    ]
    readonly property var looks: [
        {
            "text": "Phosphor",
            "edge": "top",
            "radius": 18,
            "tone": Theme.blue
        },
        {
            "text": "Paper",
            "edge": "top",
            "radius": 24,
            "tone": Theme.purple
        },
        {
            "text": "Ember",
            "edge": "bottom",
            "radius": 8,
            "tone": Theme.rose
        },
        {
            "text": "My desk",
            "edge": "top",
            "radius": 12,
            "tone": Theme.green
        }
    ]

    spacing: Metrics.gapSection

    PickerStrip {
        visible: !root.presets
        label: "Palette"
        current: 0
        model: root.palettes

        delegate: Row {
            spacing: Metrics.space2
            padding: Metrics.space8

            Repeater {
                model: parent.parent.modelData.colors

                Rectangle {
                    required property color modelData

                    width: 16
                    height: 32
                    radius: Metrics.radiusInner
                    color: modelData
                }
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: !root.presets

        SettingRow {
            text: "Accent"

            SwatchPicker {}
        }

        SettingRow {
            text: "Material"

            Segmented {
                label: "Material"
                options: ["Glass", "Solid"].map(name => ({
                            "value": name,
                            "text": name
                        }))
                value: "Glass"
            }
        }

        SettingRow {
            text: "Glow at the edges"

            Switch {
                checked: true
                Accessible.name: "Glow at the edges"
            }
        }

        SettingRow {
            text: "Dark mode"

            Segmented {
                label: "Dark mode"
                options: ["On", "Off", "With the sun"].map(name => ({
                            "value": name,
                            "text": name
                        }))
                value: "On"
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: !root.presets
        text: "Shape"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Density"

                Segmented {
                    label: "Density"
                    options: ["Comfortable", "Compact"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "Comfortable"
                }
            }

            SettingRow {
                text: "Radius of the corners"

                Slider {
                    from: 4
                    to: 30
                    value: 18
                    suffix: "px"
                    Accessible.name: "Radius of the corners"
                }
            }

            SettingRow {
                text: "Gap between windows"

                Slider {
                    from: 0
                    to: 30
                    value: 8
                    suffix: "px"
                    Accessible.name: "Gap between windows"
                }
            }
        }
    }

    // A preset as a small picture of the desktop: the edge of the bar, the corners and the accent.
    PickerStrip {
        visible: root.presets
        label: "Preset"
        current: root.variant === "mine" ? 3 : 0
        // The three presets of the shell, and then the presets that the user saved.
        model: root.variant === "mine" ? root.looks : root.looks.slice(0, 3)

        delegate: Column {
            spacing: Metrics.space6
            padding: Metrics.space6

            Rectangle {
                width: 112
                height: 68
                radius: Metrics.radiusInner
                color: Theme.desktop

                Rectangle {
                    x: Metrics.space6
                    y: parent.parent.parent.modelData.edge === "top" ? Metrics.space4 : parent.height - height - Metrics.space4
                    width: parent.width - 2 * Metrics.space6
                    height: 8
                    radius: Math.min(4, parent.parent.parent.modelData.radius / 4)
                    color: Theme.tint(parent.parent.parent.modelData.tone, 0.7)
                }

                Rectangle {
                    x: Metrics.space6
                    y: parent.parent.parent.modelData.edge === "top" ? 18 : Metrics.space6
                    width: parent.width - 2 * Metrics.space6
                    height: 40
                    radius: parent.parent.parent.modelData.radius / 3
                    color: Theme.surface
                    border.width: Metrics.lineWidth
                    border.color: Theme.line
                }
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.presets

        SettingRow {
            text: "The style of now"

            Button {
                text: "Save as a preset"
            }
        }

        SettingRow {
            text: "A preset from a file"

            Button {
                text: "Import"
                Accessible.name: "Import a preset"
            }
        }

        SettingRow {
            visible: root.variant === "mine"
            text: "My desk"

            Row {
                spacing: Metrics.space8

                Button {
                    text: "Export"
                    Accessible.name: "Export My desk"
                }

                Button {
                    text: "Remove"
                    Accessible.name: "Remove My desk"
                }
            }
        }
    }
}
