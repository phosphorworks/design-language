// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The Bar tab of Bar. The picture at the top is the bar with its three parts. The user selects a part, and the list
// below has the widgets of that part in their order. The other tabs have the settings of the widgets.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    // The part of the bar that the list shows: left, center or right.
    property string part: variant === "right" ? "right" : variant === "center" ? "center" : "left"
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
                    "id": "layout",
                    "text": "Map of the windows",
                    "icon": "tiling"
                },
                {
                    "id": "focused",
                    "text": "Focused app",
                    "icon": "window"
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
                    "text": "Quick settings",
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
            onPicked: value => root.part = value
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            text: "Add a widget"
        }
    }

    ReorderList {
        width: Math.min(parent.width, Metrics.pageWidth)
        model: root.widgets[root.part]
    }

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "bar"
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }
}
