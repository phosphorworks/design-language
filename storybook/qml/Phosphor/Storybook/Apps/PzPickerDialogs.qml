// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The small dialogs of the settings app. `variant` selects one: "font", "window", "layout" or
// "differences".
Item {
    id: root

    property string variant: "font"

    width: loader.width
    height: loader.height

    Loader {
        id: loader

        sourceComponent: root.variant === "window" ? windowDialog : root.variant === "layout" ? layoutDialog : root.variant === "differences" ? differencesDialog : fontDialog
    }

    component ListCard: Rectangle {
        default property alias rows: listColumn.data

        height: listColumn.height + 2 * Metrics.space6
        radius: Metrics.radiusCard
        color: Theme.card

        Column {
            id: listColumn

            x: Metrics.space6
            y: Metrics.space6
            width: parent.width - 2 * Metrics.space6
        }
    }

    Component {
        id: fontDialog

        DialogCard {
            width: 520
            title: "Font of the zone numbers"
            acceptText: "Select"

            SearchField {
                width: parent.width
            }

            Row {
                width: parent.width
                spacing: Metrics.space12

                ListCard {
                    width: (parent.width - Metrics.space12) * 0.6

                    Repeater {
                        model: ["Inter", "JetBrains Mono", "Noto Sans", "Noto Serif", "Source Sans 3"]

                        ListRow {
                            required property int index
                            required property string modelData

                            width: parent.width
                            text: modelData
                            selected: index === 2
                        }
                    }
                }

                ListCard {
                    width: (parent.width - Metrics.space12) * 0.4

                    Repeater {
                        model: ["Regular", "Medium", "Bold", "Italic"]

                        ListRow {
                            required property int index
                            required property string modelData

                            width: parent.width
                            text: modelData
                            selected: index === 1
                        }
                    }
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Size"

                    Slider {
                        from: 8
                        to: 72
                        value: 28
                        suffix: "px"
                        Accessible.name: "Size"
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 72
                radius: Metrics.radiusCard
                color: Theme.field

                Text {
                    anchors.centerIn: parent
                    text: "1 2 3  Aa"
                    color: Theme.text
                    font.family: "Noto Sans"
                    font.pixelSize: 28
                    font.weight: Font.Medium
                }
            }
        }
    }

    Component {
        id: windowDialog

        DialogCard {
            width: 460
            title: "Select the app of a window"
            acceptText: "Select"

            extraText: "Read the windows again"

            SearchField {
                width: parent.width
            }

            ListCard {
                width: parent.width

                Repeater {
                    model: [
                        {
                            "text": "org.mozilla.firefox",
                            "value": "Phosphor Works"
                        },
                        {
                            "text": "org.kde.konsole",
                            "value": "~ : zsh"
                        },
                        {
                            "text": "steam",
                            "value": "Friends List"
                        },
                        {
                            "text": "org.kde.dolphin",
                            "value": "Downloads"
                        },
                        {
                            "text": "code",
                            "value": "CurveEditor.qml"
                        }
                    ]

                    ListRow {
                        required property int index
                        required property var modelData

                        width: parent.width
                        icon: "terminal"
                        text: modelData.text
                        value: modelData.value
                        selected: index === 2
                    }
                }
            }
        }
    }

    Component {
        id: layoutDialog

        DialogCard {
            width: 560
            title: "New Layout"
            acceptText: "Create Layout"

            PickerStrip {
                label: "Choose a starting point"
                current: 1
                model: [
                    {
                        "text": "Blank Canvas",
                        "windows": []
                    },
                    {
                        "text": "Columns",
                        "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]]
                    },
                    {
                        "text": "Priority",
                        "windows": [[0, 0, 0.62, 1], [0.62, 0, 0.38, 0.5], [0.62, 0.5, 0.38, 0.5]]
                    },
                    {
                        "text": "Focus",
                        "windows": [[0, 0, 0.3, 1], [0.3, 0, 0.4, 1], [0.7, 0, 0.3, 1]]
                    },
                    {
                        "text": "Grid",
                        "windows": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
                    }
                ]

                delegate: Rectangle {
                    width: 88
                    height: 54
                    radius: Metrics.radiusInner
                    color: Theme.field

                    LayoutPreview {
                        anchors.fill: parent
                        anchors.margins: Metrics.space2
                        windowColor: parent.parent.selected ? Theme.tint(Theme.accent, 0.45) : Theme.track
                        windows: parent.parent.modelData.windows.map(w => ({
                                    "x": w[0],
                                    "y": w[1],
                                    "w": w[2],
                                    "h": w[3]
                                }))
                    }
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Layout Name"

                    TextField {
                        width: 240
                        height: Metrics.controlHeight
                        text: "My Columns Layout"
                        Accessible.name: "Layout Name"
                    }
                }

                SettingRow {
                    text: "Aspect Ratio"

                    ComboBox {
                        width: 240
                        model: ["Any", "16:9", "21:9", "32:9", "Portrait"]
                        Accessible.name: "Aspect Ratio"
                    }
                }

                SettingRow {
                    text: "Open in editor after creation"

                    Switch {
                        checked: true
                        Accessible.name: "Open in editor after creation"
                    }
                }
            }
        }
    }

    Component {
        id: differencesDialog

        DialogCard {
            width: 560
            title: "Changes that the profile Work makes"
            acceptText: "Use the profile"

            Rectangle {
                width: parent.width
                height: tree.height + 2 * Metrics.space12
                radius: Metrics.radiusCard
                color: Theme.card

                SummaryTree {
                    id: tree

                    x: Metrics.padCard
                    y: Metrics.space12
                    width: parent.width - 2 * Metrics.padCard
                    labelWidth: 210
                    model: [
                        {
                            "depth": 0,
                            "text": "Snapping"
                        },
                        {
                            "depth": 1,
                            "text": "Gap between windows",
                            "pairs": [
                                {
                                    "caption": "from",
                                    "value": "8 px"
                                },
                                {
                                    "caption": "to",
                                    "value": "12 px"
                                }
                            ]
                        },
                        {
                            "depth": 1,
                            "text": "Layout of DP-1",
                            "pairs": [
                                {
                                    "caption": "from",
                                    "value": "Columns"
                                },
                                {
                                    "caption": "to",
                                    "value": "Main and side"
                                }
                            ]
                        },
                        {
                            "depth": 0,
                            "text": "Surfaces"
                        },
                        {
                            "depth": 1,
                            "text": "Windows"
                        },
                        {
                            "depth": 2,
                            "text": "Color of the glow",
                            "pairs": [
                                {
                                    "caption": "from",
                                    "value": "#3B82F6",
                                    "color": "#3B82F6"
                                },
                                {
                                    "caption": "to",
                                    "value": "#22D3EE",
                                    "color": "#22D3EE"
                                }
                            ]
                        },
                        {
                            "depth": 0,
                            "text": "Rules"
                        },
                        {
                            "depth": 1,
                            "text": "Steam friends",
                            "pairs": [
                                {
                                    "value": "Added"
                                }
                            ]
                        },
                        {
                            "depth": 1,
                            "text": "Video calls",
                            "pairs": [
                                {
                                    "value": "Removed"
                                }
                            ]
                        }
                    ]
                }
            }
        }
    }
}
