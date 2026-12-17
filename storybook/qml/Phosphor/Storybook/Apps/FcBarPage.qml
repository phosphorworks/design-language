// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The bar, a page of the Lambent module. The picture at the top is the bar with its three parts.
// The user selects a part, and the list below has the widgets of that part in their order. The
// tray, the status icons and the system numbers are parts of the bar. Thus their settings are
// sections of this page.
Column {
    id: root

    property string variant

    // The part of the bar that the list shows: left, center or right.
    readonly property string part: variant === "right" ? "right" : variant === "center" ? "center" : "left"
    readonly property var widgets: ({
            "left": [
                {
                    "id": "launcher",
                    "text": "Launcher",
                    "icon": "phosphor"
                },
                {
                    "id": "workspaces",
                    "text": "Workspaces",
                    "icon": "tray"
                },
                {
                    "id": "apps",
                    "text": "Apps",
                    "icon": "more"
                },
                {
                    "id": "focused",
                    "text": "App that has the focus",
                    "icon": "window"
                },
                {
                    "id": "layout",
                    "text": "Layout of the windows",
                    "icon": "tiling"
                }
            ],
            "center": [
                {
                    "id": "clock",
                    "text": "Clock",
                    "icon": "clock"
                }
            ],
            "right": [
                {
                    "id": "media",
                    "text": "Media",
                    "icon": "music"
                },
                {
                    "id": "tray",
                    "text": "Tray",
                    "icon": "tray"
                },
                {
                    "id": "numbers",
                    "text": "System numbers",
                    "icon": "chip"
                },
                {
                    "id": "status",
                    "text": "Status",
                    "icon": "wifi"
                },
                {
                    "id": "bell",
                    "text": "Notifications",
                    "icon": "bell"
                },
                {
                    "id": "power",
                    "text": "Power",
                    "icon": "power"
                }
            ]
        })

    spacing: Metrics.gapSection

    // The bar. The part that the list shows has the accent color.
    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 72
        radius: Metrics.radiusCard
        color: Theme.desktop

        Rectangle {
            x: Metrics.space12
            y: Metrics.space12
            width: parent.width - 2 * Metrics.space12
            height: 32
            radius: height / 2
            color: Theme.shellSurface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Repeater {
                model: ["left", "center", "right"]

                Row {
                    id: region

                    required property string modelData
                    required property int index

                    x: index === 0 ? Metrics.space8 : index === 1 ? (parent.width - width) / 2 : parent.width - width - Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space4

                    Repeater {
                        model: root.widgets[region.modelData]

                        Rectangle {
                            required property var modelData

                            width: 26
                            height: 22
                            radius: height / 2
                            color: region.modelData === root.part ? Theme.selected : "transparent"

                            Icon {
                                anchors.centerIn: parent
                                name: parent.modelData.icon
                                size: Metrics.iconSmall
                                color: region.modelData === root.part ? Theme.accent : Theme.muted
                            }
                        }
                    }
                }
            }
        }
    }

    Row {
        spacing: Metrics.gap

        Segmented {
            label: "Part of the bar"
            options: [
                {
                    "value": "left",
                    "text": "Left"
                },
                {
                    "value": "center",
                    "text": "Center"
                },
                {
                    "value": "right",
                    "text": "Right"
                }
            ]
            value: root.part
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            text: "Add a widget"
            icon.name: "plus"
        }
    }

    ReorderList {
        width: Math.min(parent.width, Metrics.pageWidth)
        model: root.widgets[root.part]
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)

        SettingRow {
            text: "Edge of the screen"

            Segmented {
                label: "Edge of the screen"
                options: ["Top", "Bottom", "Left", "Right"].map(name => ({
                            "value": name,
                            "text": name
                        }))
                value: "Top"
            }
        }

        SettingRow {
            text: "Distance from the edge"

            Slider {
                from: 6
                to: 30
                value: 16
                suffix: "px"
                Accessible.name: "Distance from the edge"
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.part === "left"
        text: "Live Phosphor indicators"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Active workspace layout mode"

                Switch {
                    checked: true
                    Accessible.name: "Active workspace layout mode in the bar"
                }
            }

            SettingRow {
                text: "Active tag filter chips"

                Switch {
                    checked: true
                    Accessible.name: "Active tag filter chips in the bar"
                }
            }

            SettingRow {
                text: "Tab group and live portal counts"

                Switch {
                    checked: true
                    Accessible.name: "Tab group and live portal counts in the bar"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.part === "right"
        text: "Tray"

        SettingGroup {
            width: parent.width

            Repeater {
                model: ["Steam", "Discord", "Syncthing"]

                SettingRow {
                    required property string modelData
                    required property int index

                    text: modelData

                    Switch {
                        checked: parent.parent.index < 2
                        Accessible.name: parent.parent.modelData + " in the bar"
                    }
                }
            }
        }
    }

    // The icons of the status chip, in their order. A switch takes an icon out of the chip.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.part === "right"
        text: "Status"

        SettingGroup {
            width: parent.width

            Repeater {
                model: ["Network", "Bluetooth", "Sound", "Battery"]

                SettingRow {
                    required property string modelData
                    required property int index

                    text: modelData

                    Switch {
                        checked: parent.parent.index !== 1
                        Accessible.name: parent.parent.modelData + " in the status chip"
                    }
                }
            }

            SettingRow {
                text: "Percent of the battery"

                Switch {
                    Accessible.name: "Percent of the battery"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.part === "right"
        text: "System numbers"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Numbers"

                ComboBox {
                    width: 230
                    model: ["Processor and memory", "Processor", "Memory", "Graphics card"]
                    Accessible.name: "Numbers"
                }
            }

            SettingRow {
                text: "Time between two values"

                Slider {
                    from: 1
                    to: 10
                    value: 2
                    suffix: "s"
                    Accessible.name: "Time between two values"
                }
            }
        }
    }
}
