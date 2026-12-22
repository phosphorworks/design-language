// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// Window decoration theme picker, title bar layout, actions, and shadows in the Title bars tab of Windows.
Column {
    id: root

    property string variant
    property string tab

    readonly property var themes: [
        {
            "text": "Phosphor",
            "barHeight": 16,
            "radius": 10,
            "accentBorder": true,
            "buttonsLeft": false
        },
        {
            "text": "Compact",
            "barHeight": 11,
            "radius": 6,
            "accentBorder": false,
            "buttonsLeft": false
        },
        {
            "text": "Classic",
            "barHeight": 18,
            "radius": 4,
            "accentBorder": false,
            "buttonsLeft": false
        },
        {
            "text": "Minimal",
            "barHeight": 14,
            "radius": 12,
            "accentBorder": true,
            "buttonsLeft": true
        }
    ]

    spacing: Metrics.gapSection

    PickerStrip {
        label: "Decoration theme"
        current: 0
        model: root.themes

        delegate: Item {
            id: preview

            readonly property var spec: parent.modelData

            width: 112
            height: 64

            Rectangle {
                anchors.fill: parent
                anchors.margins: Metrics.space6
                radius: preview.spec.radius
                color: Theme.surface
                border.width: preview.spec.accentBorder ? Metrics.focusWidth : Metrics.lineWidth
                border.color: preview.spec.accentBorder ? Theme.accent : Theme.line

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: parent.border.width
                    anchors.rightMargin: parent.border.width
                    anchors.topMargin: parent.border.width
                    height: preview.spec.barHeight
                    topLeftRadius: Math.max(0, parent.radius - parent.border.width)
                    topRightRadius: topLeftRadius
                    color: Theme.card

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: preview.spec.buttonsLeft ? parent.left : undefined
                        anchors.right: preview.spec.buttonsLeft ? undefined : parent.right
                        anchors.margins: Metrics.space6
                        spacing: Metrics.space4

                        Repeater {
                            model: 3

                            Rectangle {
                                width: 5
                                height: 5
                                radius: 3
                                color: Theme.muted
                            }
                        }
                    }
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Decorations"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Decoration mode"

                Segmented {
                    label: "Decoration mode"
                    options: [
                        {
                            "value": "Server",
                            "text": "Server"
                        },
                        {
                            "value": "Client",
                            "text": "Client"
                        },
                        {
                            "value": "Auto",
                            "text": "Auto"
                        }
                    ]
                    value: "Server"
                }
            }

            SettingRow {
                text: "Title bar height"

                SpinBox {
                    from: 24
                    to: 64
                    value: 36
                    suffix: "px"
                    Accessible.name: "Title bar height"
                }
            }

            SettingRow {
                text: "Button side"

                Segmented {
                    label: "Button side"
                    options: [
                        {
                            "value": "Right",
                            "text": "Right"
                        },
                        {
                            "value": "Left",
                            "text": "Left"
                        }
                    ]
                    value: "Right"
                }
            }

            SettingRow {
                text: "Double click on title bar"

                ComboBox {
                    width: 230
                    model: ["Maximize", "Shade", "Minimize", "Nothing"]
                    currentIndex: 0
                    Accessible.name: "Double click on title bar"
                }
            }

            SettingRow {
                text: "Middle click on title bar"

                ComboBox {
                    width: 230
                    model: ["Lower", "Close", "Shade", "Nothing"]
                    currentIndex: 0
                    Accessible.name: "Middle click on title bar"
                }
            }

            SettingRow {
                text: "Theme colors"

                Segmented {
                    label: "Theme colors"
                    options: [
                        {
                            "value": "Palette",
                            "text": "Follow palette"
                        },
                        {
                            "value": "Pack",
                            "text": "Theme pack"
                        }
                    ]
                    value: "Palette"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Shadows"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Window shadows"

                Switch {
                    checked: true
                    Accessible.name: "Window shadows"
                }
            }

            SettingRow {
                text: "Shadow radius"

                Slider {
                    from: 0
                    to: 64
                    value: 16
                    suffix: "px"
                    Accessible.name: "Shadow radius"
                }
            }
        }
    }
}
