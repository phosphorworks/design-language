// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The library: the packs of effects, the curves and the sets that the user can use on other
// pages. A pack is a card with its name, its kind and where the app uses it. A pack has no
// picture, because its effect is motion. The dialog of a pack shows the preview.
Item {
    id: root

    property string variant
    property string tab

    readonly property bool curves: tab === "Curves"
    readonly property bool sets: tab === "Sets"
    readonly property bool packs: !curves && !sets
    readonly property var _decorations: [
        {
            "text": "Ambience",
            "packs": [
                {
                    "text": "Fireflies",
                    "params": 6,
                    "uses": 0
                },
                {
                    "text": "Glow",
                    "params": 8,
                    "uses": 1
                }
            ]
        },
        {
            "text": "Blur",
            "packs": [
                {
                    "text": "Frosted Glass",
                    "params": 19,
                    "uses": 0
                },
                {
                    "text": "Rain on Glass",
                    "params": 16,
                    "uses": 0
                }
            ]
        },
        {
            "text": "Borders",
            "packs": [
                {
                    "text": "Border",
                    "params": 11,
                    "uses": 3
                },
                {
                    "text": "Gradient Border",
                    "params": 7,
                    "uses": 0
                },
                {
                    "text": "Pulse Border",
                    "params": 8,
                    "uses": 0
                }
            ]
        }
    ]
    readonly property var groups: variant === "empty" ? [] : tab === "Decorations" ? _decorations : [
        {
            "text": tab === "Overlays" ? "Audio" : "Appearance",
            "packs": [
                {
                    "text": tab === "Overlays" ? "Sonic ripple" : "Fade and scale",
                    "params": 4,
                    "uses": 3
                },
                {
                    "text": "Glitch",
                    "params": 7,
                    "uses": 1
                },
                {
                    "text": "Burn",
                    "params": 9,
                    "uses": 0
                },
                {
                    "text": "Neon dissolve",
                    "params": 12,
                    "uses": 0,
                    "user": true
                }
            ]
        },
        {
            "text": "Geometry",
            "packs": [
                {
                    "text": "Slide",
                    "params": 3,
                    "uses": 2
                },
                {
                    "text": "Wobble",
                    "params": 5,
                    "uses": 0
                }
            ]
        }
    ]

    Column {
        width: parent.width
        visible: root.packs
        spacing: Metrics.space16

        Item {
            width: parent.width
            height: search.height

            SearchField {
                id: search

                width: 240
                text: root.variant === "empty" ? "plasma" : ""
            }

            Segmented {
                anchors.left: search.right
                anchors.leftMargin: Metrics.space12
                anchors.verticalCenter: parent.verticalCenter
                label: "Source"
                options: [
                    {
                        "value": "all",
                        "text": "All"
                    },
                    {
                        "value": "built-in",
                        "text": "Built-in"
                    },
                    {
                        "value": "user",
                        "text": "User"
                    }
                ]
                value: "all"
            }

            Button {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Add a pack"
            }
        }

        Repeater {
            model: root.groups

            SettingSection {
                id: group

                required property var modelData

                width: parent.width
                text: modelData.text

                Flow {
                    width: parent.width
                    spacing: Metrics.space12

                    Repeater {
                        model: group.modelData.packs

                        Rectangle {
                            id: card

                            required property var modelData

                            width: (parent.width - 2 * Metrics.space12) / 3
                            height: 84
                            radius: Metrics.radiusCard
                            color: Theme.card

                            Row {
                                x: Metrics.padCard
                                y: Metrics.space12
                                spacing: Metrics.space8

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: card.modelData.text
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textBody
                                    font.weight: Metrics.weightStrong
                                }

                                Chip {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: card.modelData.user === true
                                    text: "User"
                                    iconName: "user"
                                }
                            }

                            Text {
                                x: Metrics.padCard
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Metrics.space12
                                text: card.modelData.params + " parameters"
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }

                            Chip {
                                anchors.right: parent.right
                                anchors.rightMargin: Metrics.padCard
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Metrics.space10
                                visible: card.modelData.uses > 0
                                text: "In use"
                                iconName: "check"
                                tone: "accent"
                            }
                        }
                    }
                }
            }
        }

        EmptyState {
            width: parent.width
            height: 280
            visible: root.groups.length === 0
            iconName: "search"
            text: "No pack has this name"
        }
    }

    // The curves that the user can give to an animation.
    Column {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.curves
        spacing: Metrics.gapSection

        SettingSection {
            text: "Built-in"

            SettingGroup {
                width: parent.width

                CurveRow {
                    text: "Standard"
                    value: "0.33, 1.00, 0.68, 1.00"
                }

                CurveRow {
                    text: "Snappy"
                    points: [0.25, 1, 0.5, 1]
                    value: "0.25, 1.00, 0.50, 1.00"
                }

                CurveRow {
                    text: "Overshoot"
                    points: [0.18, 0.89, 0.32, 1.28]
                    value: "0.18, 0.89, 0.32, 1.28"
                }
            }
        }

        SettingSection {
            text: "User"

            SettingGroup {
                width: parent.width

                CurveRow {
                    text: "Slow start"
                    points: [0.7, 0, 0.84, 0]
                    value: "0.70, 0.00, 0.84, 0.00"
                    user: true
                }

                CurveRow {
                    text: "Late overshoot"
                    points: [0.68, -0.2, 0.27, 1.4]
                    value: "0.68, -0.20, 0.27, 1.40"
                    user: true
                }
            }
        }
    }

    component CurveRow: SettingRow {
        id: curveRow

        property var points: [0.33, 1, 0.68, 1]
        property string value
        property bool user: false

        Row {
            spacing: Metrics.space12

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: curveRow.value
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            CurveEditor {
                anchors.verticalCenter: parent.verticalCenter
                width: 60
                height: 32
                plain: true
                low: -0.3
                high: 1.4
                x1: curveRow.points[0]
                y1: curveRow.points[1]
                x2: curveRow.points[2]
                y2: curveRow.points[3]
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: curveRow.user
                iconName: "close"
                text: "Delete " + curveRow.text
            }
        }
    }

    // A set has the values of many pages. The user saves the state of the app as a set and
    // applies it again later.
    Column {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.sets
        spacing: Metrics.gapSection

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Save current state"

                Row {
                    spacing: Metrics.space8

                    TextField {
                        width: 170
                        height: Metrics.controlHeight
                        placeholderText: "Name"
                        Accessible.name: "Name of the set"
                    }

                    Button {
                        text: "Save"
                    }
                }
            }
        }

        SettingGroup {
            width: parent.width

            Repeater {
                model: [
                    {
                        "text": "Calm",
                        "parts": "Animations, 3 surfaces",
                        "active": true
                    },
                    {
                        "text": "Neon",
                        "parts": "Animations, 5 surfaces, overlay",
                        "active": false
                    },
                    {
                        "text": "No effects",
                        "parts": "Animations",
                        "active": false
                    }
                ]

                SettingRow {
                    id: setRow

                    required property var modelData

                    text: modelData.text

                    Row {
                        spacing: Metrics.space8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: setRow.modelData.parts
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: setRow.modelData.active
                            text: "Active"
                            iconName: "check"
                            tone: "accent"
                        }

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !setRow.modelData.active
                            text: "Apply"
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Delete " + setRow.modelData.text
                        }
                    }
                }
            }
        }

        DropZone {
            width: parent.width
            text: "Drop a set file here to import it"

            Button {
                text: "Select a file"
            }
        }
    }
}
